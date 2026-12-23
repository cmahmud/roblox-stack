def apply(src):
    i=src.index("\t\tlocal function action(n,title,x,width,bg,fg,fn,sz)\n")
    j=src.index("\t\tlocal inset=",i)
    inner=src[i:j]
    i0=inner.index("\t\t\tlocal b=button(footer,n)")
    body=inner[i0:inner.rindex("\t\tend\n")]
    body=body.replace("button(footer,n)","button(parent,n)")
    body=body.replace('\t\t\tlocal spent=sold and n~="OpenAgain"\n',"")
    body=body.replace("box(b,x,math.floor((footerH-48)/2),width,48)","box(b,x,y,width,48)")
    body='\n'.join(line[2:] if line.startswith('\t\t') else line for line in body.split('\n'))
    helper="local function rewardAction(parent,n,title,x,y,width,faceH,bg,fg,fn,sz,spent)\n\tlocal cy=math.floor((48-faceH)/2)+2\n"+body+"end\n"
    wrapper='''\t\tlocal function action(n,title,x,width,bg,fg,fn,sz)
            return rewardAction(footer,n,title,x,math.floor((footerH-48)/2),width,faceH,bg,fg,fn,sz,sold and n~="OpenAgain")
        end
'''
    src=src[:i]+wrapper+src[j:]
    old="\t\tlocal cy=math.floor((48-faceH)/2)+2\n"
    assert src.count(old)==1
    src=src.replace(old,"",1)
    src=src.replace("local function batchSummary(w,h)\n",helper+"local function batchSummary(w,h)\n",1)
    a=src.index("local function batchSummary(w,h)\n")
    z=src.index("renderStage=function(w,h)\n",a)
    b=src[a:z]
    old="local y0=lineH+23;local fh=math.clamp(math.floor(h*.19),35,48)"
    assert b.count(old)==1
    b=b.replace(old,"local y0=lineH+23;local fh=48",1)
    old="local fkey=(bw-10)/3"
    new='''local inset=math.clamp(math.floor(bw*.033),5,23)
    local gap=math.clamp(math.floor((bw-252)*.064+4),4,27)
    local fkey=math.floor((bw-2*inset-2*gap)/3)
    local faceH=math.clamp(math.round(h*.115),UIS.TouchEnabled and 33 or 27,38)
    local keySize=math.clamp(math.floor(faceH*.76),18,25)
    local function footerAction(n,label,column,color,fn)
        local btn=rewardAction(host,n,label,inset+column*(fkey+gap),h-fh,fkey,faceH,color,ink,function()
            if here() then fn() end
        end,keySize,false)
        btn.Caption.TextScaled=true
        local fit=Instance.new("UITextSizeConstraint")
        fit.MinTextSize=12;fit.MaxTextSize=keySize;fit.Parent=btn.Caption
    end'''
    assert b.count(old)==1;b=b.replace(old,new,1)
    for old,new in [
     ('key(host,"OpenAgain","Open Again",3,h-fh,fkey,fh,C("95CAFF"),function()', 'footerAction("OpenAgain",fkey<106 and "OPEN\\nAGAIN" or "OPEN AGAIN",0,C("7EBEFF"),function()'),
     ('key(host,"SellResults","Sell All Results",5+fkey,h-fh,fkey,fh,C("FFA29C"),function()', 'footerAction("SellResults","SELL ALL",1,C("FF8C86"),function()'),
     ('key(host,"KeepAll","Keep All",7+2*fkey,h-fh,fkey,fh,C("DBCAFF"),function()', 'footerAction("KeepAll","KEEP",2,C("CFBBF6"),function()'),
     ('key(row,"Sell","Sell"', 'key(row,"Sell","SELL"'),('key(row,"Equip","Equip"', 'key(row,"Equip","EQUIP"'),
     ('C("FFC2BC")','C("FF8C86")'),('C("ACEAC2")','C("85DDA7")'),
     ('false,false,"Equip"','false,false,"EQUIP"'),('"Gone" or owned and owned.locked and "Locked" or "Sell"','"Gone" or owned and owned.locked and "Locked" or "SELL"')]:
        assert old in b,old
        b=b.replace(old,new)
    # Keep the exact server action values; only the visible Equip caption is uppercase.
    b=b.replace('false,false,"EQUIP"','false,false,"Equip"').replace('or nextWear\n','or string.upper(nextWear)\n')
    return src[:a]+b+src[z:]
