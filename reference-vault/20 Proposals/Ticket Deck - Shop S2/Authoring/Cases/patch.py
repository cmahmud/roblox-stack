"""In-memory, anchored S1 -> S2 Cases delta. No imports, I/O or other UI edits."""
def apply(src: str) -> str:
    lo = src.index('\tlocal function resetTitle()\n', src.index('renderStage=function(w,h)'))
    hi = src.index('\nstart=function()', lo)
    body = src[lo:hi]
    def change(old, new):
        nonlocal body
        if body.count(old) != 1:
            raise ValueError("Cases S2: missing or ambiguous anchor " + repr(old[:70]))
        body = body.replace(old, new)
    change('\t\tamountLabel.RichText=true;', '''\t\tif amountLabel.Name=="Payout" then
\t\t\tamountLabel.Name="Amount"
\t\t\tbox(amountLabel,4,2+cap+nameH,middle-8,amountH)
\t\tend
\t\tamountLabel.RichText=true;''')
    # Only the repeat button may accept a stamped, current receipt.
    change('resultVersion==token and stampReceipt~=k',
           'resultVersion==token and ((stampReceipt==k)==(expected=="Sold"))')
    # Keep the same compact housing. Green payout replaces quote, never actions.
    a = body.index('\t\tif sold or kept or equipped then')
    b = body.index('\t\t\tlocal topH=',a)
    change(body[a:b], '''\t\tif kept or equipped then
\t\t\tlocal title=equipped and "EQUIPPED" or "KEPT"
\t\t\tlocal note=equipped and "Preview only  ·  Avatar unchanged" or "Preview only  ·  Nothing saved"
''')
    # Keep original overprint and fitted mannequin. Remove footer confetti that
    # would overlap buttons and avoid motion on the amount when opening fast.
    a = body.index('\t\t\tif sold then')
    b = body.index('\t\t\t\t\tif middle>=352 then',a)
    c = body.index('\t\t\tif fresh and not reduced() then\n\t\t\t\tlocal pos=line.Position',b)
    d = body.index('\t\t-- Keep the slim',c)
    stamp = '\n'.join(line[1:] for line in body[a:b].splitlines()[1:])
    change(body[a:d],body[c:d]+'''\t\tif sold then
\t\t\t-- S2: show the exact mock payout in the quote's existing slot.
\t\t\t-- Retain the hero, quantity, dismiss button and full action strip.
\t\t\tkicker.Text="MOCK SALE  ·  BALANCE UNCHANGED"
\t\t\tamountLabel.Name="Payout"
\t\t\tbox(amountLabel,48,2+cap+nameH,middle-96,amountH)
\t\t\tamountLabel.Text="+"..amount.." CASE-BUX"
\t\t\tamountLabel.TextColor3=dollars
'''+stamp+'''
\t\t\tend
\t\tend
''')
    change('local function action(n,title,x,width,bg,fg,fn,sz)\n\t\t\tlocal b=button(footer,n)',
           '''local function action(n,title,x,width,bg,fg,fn,sz)
\t\t\tlocal b=button(footer,n)
\t\t\t-- A sold preview has no item left to sell, equip or keep.
\t\t\t-- Leave disabled controls in place without input connections.
\t\t\tlocal spent=sold and n~="OpenAgain"
\t\t\tif spent then
\t\t\t\tb.Active=false;b.Selectable=false;b.Interactable=false
\t\t\t\tbg=bg:Lerp(C("E1E7EC"),.81);fg=C("526171")
\t\t\tend''')
    change('\t\t\tlocal over=false', '\t\t\tif spent then return b,face end\n\t\t\tlocal over=false')
    change('if not ready() or balance<costs[index]', 'if not valid(sold and "Sold" or "Reward") or balance<costs[index]')
    change('\t\t\t\t\t-- No rebuild, close, yield, debounce, replay or animation controller.',
           '''\t\t\t\t\tif sold then
\t\t\t\t\t\t-- No wait, menu, or reel. Retire the old stamp and its
\t\t\t\t\t\t-- queued sound; rearm the strip for a distinct receipt.
\t\t\t\t\t\taudio:Stop()
\t\t\t\t\t\tlocal stamp=panel:FindFirstChild("SoldStamp")
\t\t\t\t\t\tif stamp then stamp:Destroy() end
\t\t\t\t\t\tstate="Reward";nextSample(true)
\t\t\t\t\t\tshowReward(false);event();instantCue()
\t\t\t\t\t\treturn
\t\t\t\t\tend
\t\t\t\t\t-- No rebuild, close, yield, debounce, replay or animation controller.''')
    change('action("Quicksell",saleConfirmEnabled() and "SELL…" or "SELL"', 
           'action("Quicksell",not sold and saleConfirmEnabled() and "SELL…" or "SELL"')
    change('\ttask.delay(sale and 1.20 or disposition=="Equipped" and 1.10 or .70,function()',
           '''\tif sale then return end -- Remain SOLD until explicit repeat or dismissal.
\ttask.delay(disposition=="Equipped" and 1.10 or .70,function()''')
    return src[:lo]+body+src[hi:]

