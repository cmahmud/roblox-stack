"""Ticket Deck U1: move Settings into the rail. Pure anchored transform."""
def patch_dock(s):
    def edit(old,new):
        nonlocal s
        if s.count(old)!=1: raise ValueError(f"U1 dock: expected one anchor: {old[:90]!r}; got {s.count(old)}")
        s=s.replace(old,new,1)
    def region(a,b,new):
        i=s.index(a); j=s.index(b,i+len(a))
        edit(s[i:j],new)
    edit('local keys={"Click","Cases","Inventory","Trade","Shop","Marketplace","Rebirth","Upgrades"}',
         'local keys={"Click","Cases","Inventory","Trade","Shop","Marketplace","Rebirth","Upgrades","SettingsGear"}')
    edit('local glyphs={1,3,2,4,5,7,8,6}','local glyphs={1,3,2,4,5,7,8,6,11}')
    edit('"MARKET","REBIRTH","UPGR."}', '"MARKET","REBIRTH","UPGR.","SETTINGS"}')
    edit('"MARKET","REBIRTH","UPGRADES"}', '"MARKET","REBIRTH","UPGRADES","SETTINGS"}')
    edit('C("CAA0FF"),C("DEC6A5")}', 'C("CAA0FF"),C("DEC6A5"),C("C8CFD8")}')
    edit('\telseif id==9 then -- mint bundles', '''\telseif id==11 then
\t\tf.Name="MachinedGear"
\t\t-- Eight teeth, with a slate cut edge under the white enamel.
\t\tlocal function cog(offset,col)
\t\t\tfor tooth=0,3 do
\t\t\t\tlocal bar=R(9.8,1+offset,4.4,22,col)
\t\t\t\tbar.Rotation=tooth*45
\t\t\tend
\t\t\tlocal hub=R(3.4,3.4+offset,17.2,17.2,col)
\t\t\tlocal edge=Instance.new("UICorner");edge.CornerRadius=UDim.new(1,0);edge.Parent=hub
\t\tend
\t\tcog(1,d);cog(0,h)
\t\tlocal bore=R(8.2,8.2,7.6,7.6,d)
\t\tlocal rim=Instance.new("UICorner");rim.CornerRadius=UDim.new(1,0);rim.Parent=bore
\telseif id==9 then -- mint bundles''')
    region('local grip=button(root,"SettingsGear")','local opts=frame(root,"HUDOptions"','')
    a=s.index('local function settle(i,force)');b=s.index('local function change(i)',a)
    old=s[a:b]
    new=old.replace('selected==i','lit').replace('local y=q.press','local lit=selected==i or (i==9 and opts.Visible)\n\tlocal y=q.press')
    edit(old,new)
    edit('local b=button(deck,name)','local b=button(deck,name)\n\tb.LayoutOrder=i')
    edit('if i==1 then minted() else change(i) end','''if i==1 then minted()
\t\telseif i==9 then
\t\t\t-- Use the existing preferences window, not a second tray/surface.
\t\t\tif selected>0 then change(selected);tray.Visible=false end
\t\t\topts.Visible=not opts.Visible
\t\t\tlayout();play(s2)
\t\telse change(i) end''')
    region('grip.Activated:Connect(function()', 'relocate.Activated:Connect(toggleWallet)', '')
    edit('local two=portrait or (landscape and w<430)','local two=portrait or (landscape and w<472)')
    edit('-- One row when it fits; 4x2 portrait/compact landscape. Height never shrinks below 48.',
         '-- Nine actions within the existing width cap. Narrow layouts use a double-width Click over two cells.')
    edit('local g=w<600 and 3 or landscape and 4 or math.floor(6*factor+.5)\n\tlocal pad=landscape and 5 or 6',
         'local g=w<276 and 2 or w<600 and 3 or landscape and 4 or math.floor(6*factor+.5)\n\tlocal pad=w<276 and 3 or landscape and 5 or 6')
    edit('local needed=two and (48*4+3*g+2*pad) or (48*8+7*g+2*pad+10)\n\tif dx<needed then dx=math.min(w-12,needed) end',
         '''local needed=two and (48*5+4*g+2*pad) or (48*9+8*g+2*pad)
\tif dx<needed then dx=math.min(w-6,needed) end''')
    edit('local dy=rows*height+(rows-1)*g+2*pad','''-- Short, almost-square safe canvases: protect movement controls before growing the two rows.
\tif two then height=math.max(48,math.min(height,math.floor((h-reserve-48-g-2*pad)/2))) end
\tlocal dy=rows*height+(rows-1)*g+2*pad''')
    region('\tlocal n=two and 4 or 8\n','\t\tbox(q.button,x,pad+row*(height+g),b,height)', '''\tlocal n=two and 5 or 9
\tlocal useful=dx-2*pad-(n-1)*g
\tlocal primary=two and 0 or math.min(useful-48*8,math.floor(useful*(landscape and .158 or .17)))
\tfor i,q in ipairs(cells) do
\t\tlocal row=two and i>4 and 1 or 0
\t\tlocal x,b
\t\tif two then
\t\t\tlocal col=i==1 and 0 or row==0 and i or i-5
\t\t\tlocal span=i==1 and 2 or 1
\t\t\tlocal start=math.floor(useful*col/5)
\t\t\tx=pad+start+g*col;b=math.floor(useful*(col+span)/5)-start+(span-1)*g
\t\telseif i==1 then
\t\t\tx=pad;b=primary
\t\telse
\t\t\tlocal rest=useful-primary
\t\t\tlocal start=math.floor(rest*(i-2)/8)
\t\t\tx=pad+primary+start+(i-1)*g;b=math.floor(rest*(i-1)/8)-start
\t\tend
''')
    edit('cells[i]=q','''cells[i]=q
\tif i==9 then
\t\tcells[8].button.NextSelectionRight=b
\t\tb.NextSelectionLeft=cells[8].button
\tend''')
    edit('-- SafeCanvas excludes the native top bar. Keep a separate right-hand lane\n\t-- for the player list and a 48px gear near the dock, not on the currency.',
         '-- SafeCanvas excludes the native top bar. Settings is now a rail cell, not a wallet control.')
    region('\tlocal gx,gy=effectiveTop and xx+3 or wx+ww+6,yy-54','\tcredit.Size=UDim2.fromOffset(72,21)','')
    edit('\tgrip.Visible=not modal and not shortSettings and not tray.Visible\n','')
    edit('local ox=math.clamp(gx,8,math.max(8,w-ow-8))\n\tlocal oy=yy-oh-61',
         'local ox=math.clamp(xx+dx-pad-ow,8,math.max(8,w-ow-8))\n\tlocal oy=yy-oh-(effectiveTop and 9 or 61)')
    edit('portrait and "Portrait 4×2" or landscape and (two and "Compact landscape 4×2"','portrait and "Portrait 4+5" or landscape and (two and "Compact landscape 4+5"')
    region('  local gx,gy=grip.Position.X.Offset,grip.Position.Y.Offset','  local digitW=math.round((52+math.max(#value-5,0)*8)*factor)','')
    assert 'grip.Visible' not in s and s.count('"SettingsGear"')==1 and ']]>' not in s
    return s
