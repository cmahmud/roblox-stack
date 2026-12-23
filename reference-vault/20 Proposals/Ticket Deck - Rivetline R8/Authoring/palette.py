"""R8 display-only patch, applied to the verified R7 LocalScript by assemble.py."""
import re
from pathlib import Path

def apply(source):
    def one(before, after):
        nonlocal source
        assert source.count(before)==1,(before[:90],source.count(before))
        source=source.replace(before,after,1)
    def span(a,b,new):
        p=source.index(a)
        one(source[p:source.index(b,p)],new)
    one('local green=C("42DB8F")','local green=C("88E5A6")')
    one('local colors={green,C("FF6D56"),C("F4B932"),C("42BCFF"),C("A1E463"),C("F878B9"),C("C394FF"),C("43E2CF")}',
        '''-- R8: the pocket-sized sky case, cornflower pack and tangerine market
-- of videos 7–9. Map by destination rather than by historical button index.
local colors={green,C("73CEFF"),C("90ABFF"),C("7BEDFF"),C("FF9488"),C("DEC6A5"),C("FFAC6C"),C("CAA0FF")}''')
    one('-- R6: v4 hitboxes and settings; charcoal rail with seven vitreous colour fields.',
        '-- Ticket Deck hitboxes are fixed. Ink labels sit on the same stock as their icons.')
    one('local fields={C("0A6042"),C("B93139"),C("946012"),C("08679F"),C("297146"),C("A12B67"),C("6639AB"),C("027073")}',
        'local fields=colors')
    one('or (selected==i and C("284654") or tone)','or (q.press and fields[i]:Lerp(ink,.06) or (q.hover or selected==i) and fields[i]:Lerp(C("FFFFFF"),.17) or fields[i])')
    one('q.f.BackgroundTransparency=i==1 and 0 or (selected==i and .04 or q.hover and .16 or .32)',
        'q.f.BackgroundTransparency=(i==1 or q.press or selected==i) and 0 or q.hover and .025 or .07')
    one('q.inlay.BackgroundTransparency=selected==i and .01 or q.hover and .09 or .24',
        'q.inlay.BackgroundTransparency=selected==i and .52 or q.hover and .47 or .28')
    one('q.rule.BackgroundColor3=selected==i and C("FFFFFF") or colors[i]',
        'q.rule.BackgroundColor3=selected==i and C("FFFFFF") or colors[i]:Lerp(C("FFFFFF"),.48)')
    one('if i==1 then enamel(f,C("73EEA6"),C("3DD28B"),C("20915F")) end',
        'if i==1 then enamel(f,C("AEF4BC"),C("89EBA8"),C("5ED099")) end')
    one('local index=bar(face,.25,.976,.50,.024,colors[i],0)','local index=bar(face,.25,.968,.50,.032,ink,0)')
    one('crease(inlay,146,.40,C("FFFFFF"),C("D9DFED"))','crease(inlay,146,.40,C("FFFFFF"),C("F0F4FC"))')
    one('ic=tx(face,glyph,0,0,24,C("F8FCFF"),colors[i]:Lerp(C("FFFFFF"),.58),C("FFFFFF"),fields[i]:Lerp(ink,.62))',
        '''-- A small, hue-matched cut edge keeps ivory pictograms legible on the lighter stock.
\t\tlocal shadow=fields[i]:Lerp(ink,.66)
\t\tic=tx(face,glyph,0,0,24,C("F8FCFF"),shadow,C("FFFFFF"),fields[i]:Lerp(ink,.83))''')
    one('local t=label(face,"Title",full[i],"head",13,i==1 and C("0C301F") or C("FCFCFF"))',
        'local t=label(face,"Title",full[i],"head",13,i==1 and C("0C301F") or ink)')
    one('local rest=on and col or sheet','local rest=on and sheet:Lerp(brights[i],.46) or sheet')
    one('nameSize,on and sheet or col,Enum.Font.Oswald,left)','nameSize,on and ink or col,Enum.Font.Oswald,left)')
    one('edge(row,"Selection",i==5 and gold or brights[i],0,0,4,step)','edge(row,"Selection",col,0,0,4,step)')
    one('step,20,on and sheet or mid,Enum.Font.SourceSansSemibold,right)','step,20,on and ink or mid,Enum.Font.SourceSansSemibold,right)')
    one('on and col:Lerp(ink,.1) or sheet:Lerp(col,.082)','on and rest:Lerp(sheet,.23) or sheet:Lerp(brights[i],.12)')
    one('open.Active then tween(open,{BackgroundColor3=C("63EC96")}', 'open.Active then tween(open,{BackgroundColor3=C("ABF1C3")}')
    span('-- The colored stock is continuous,','-- Two fine, backlit brass pins.',
        '''-- R8 keeps the historical contiguous fields. Leave only a small ramp so
-- crops read as a moving run of colored paper, not seven pools of neon light.
-- These are UI pigments, not the separate authored case paints.
local fields={
\t{"788EFF","829EFF","778BFA"}, {"74E2AC","86EBB9","70DBA6"},
\t{"FF8986","FF9592","FB807D"}, {"FFD458","FFE07A","F8CB53"},
\t{"35384C","474A61","34374A"}, {"CD83FC","D58BFF","C97AF5"},
\t{"FF9E55","FFAF69","FD9749"},
}
''')
    # The paper, iris, mesh, clock and split pointer are unchanged.
    one('local labels=names\n','')
    span('\tlocal header=readout(panel,"Name",names[index]', '\tlocal cap=math.floor((headH-2)*.309)', '')
    one('\t\theader.Visible=moving\n\t\theader.TextTransparency=math.clamp(feed*3,0,1)\n','')
    one('local unlockHead=brief and 29 or 40\n\tlocal bx,by,bw,bh=ox+1,unlockHead,middle-2,paperH-unlockHead',
        '''-- Give the hardware the space formerly used by the tier title.
\tlocal bx,by,bw,bh=ox+1,6,middle-2,paperH-12''')
    one('kicker.Text="YOU UNBOXED.."','''kicker.Text="YOU UNBOXED.."
\t\t-- Rebind ink on every repeated draw. No text naming a tier, no glow
\t\t-- that could reveal the result in advance during an ordinary opening.
\t\titemName.TextColor3=registerInks[entry[2]]
\t\tif not active("Opening") then rim.Color=registerInks[entry[2]] end''')
    one("""..' mock CASE-BUX  <font color="#'..registerInks[entry[2]]:ToHex()..'">·  '..labels[entry[2]]..'</font>'""", """..' mock CASE-BUX'""")
    one('amountLabel.Text=labels[entry[2]]\n\t\t\t\tamountLabel.TextColor3=registerInks[entry[2]]',
        '''amountLabel.Text=""
\t\t\t\tlocal shift=math.floor(amountH*.5)
\t\t\t\tbox(kicker,titleInset,2+shift,middle-titleInset*2,cap)
\t\t\t\tbox(itemName,titleInset,2+cap+shift,middle-titleInset*2,nameH)''')
    one('touch target. White lettering uses darker, saturated paper colors.',
        'touch target. Dark ink preserves legibility on lightly dyed stock.')
    one('local nextColor=bg:Lerp(ink,pressed and .21 or over and .11 or 0)',
        'local nextColor=pressed and bg:Lerp(ink,.085) or over and bg:Lerp(sheet,.16) or bg')
    one('local onColor=C("FFFFFF")','local onColor=ink')
    one('local danger=C("AE1930")','local danger=C("FF7977")')
    one('face.BackgroundColor3=C("774E58")','face.BackgroundColor3=C("D7C5C4")')
    one('costOK and C("166CAF") or C("506471")','costOK and C("7EBEFF") or C("CCD5DC")')
    one('C("C33440"),onColor','C("FF8C86"),onColor')
    one('C("177542"),onColor','C("92D29D"),onColor')
    one('C("485C76"),onColor','C("CFBBF6"),onColor')
    one('skipW,48,C("225F9A"),white','skipW,48,C("89C9FF"),ink')
    assert 'labels[entry[2]]' not in source
    return source

