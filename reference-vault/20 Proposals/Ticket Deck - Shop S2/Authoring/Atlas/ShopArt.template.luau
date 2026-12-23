-- Ticket Deck • Shop S2 | local packed art. One shared atlas per client.
-- File contains pixels, not references to another Studio session's objects.
-- Never save ImageContent back into the place; rehydrate it at first use.
local fallback=(function()
__FALLBACK__
end)()
local W,H=__W__,__H__
local digest="__SHA__"
local catalog={__CATALOG__}
local rects={
__RECTS__
}
local shop={}
local sheet,content,sink
local seen,missed={},{}
local state,check="Idle","NotRun"
local function record()
    if not sink then return end
    local mounted,failed={},{}
    for _,key in ipairs(catalog) do
        if seen[key] then table.insert(mounted,key) end
        if missed[key] then table.insert(failed,key) end
    end
    sink:SetAttribute("ShopArtState",state)
    sink:SetAttribute("ShopArtReadback",check)
    sink:SetAttribute("ShopArtCatalog",table.concat(catalog,","))
    sink:SetAttribute("ShopArtMounted",table.concat(mounted,","))
    sink:SetAttribute("ShopArtBound",#mounted)
    sink:SetAttribute("ShopArtFallback",table.concat(failed,","))
    sink:SetAttribute("ShopArtDigest",digest)
end
function shop.observe(target)
    sink=target
    record()
end
local function load()
    if content or state~="Idle" then return content end
    local stage="Decode"
    local ok,value=pcall(function()
        local enc=game:GetService("EncodingService")
        local encoded=table.concat({
__CHUNKS__
        })
        local packed=enc:Base64Decode(buffer.fromstring(encoded))
        local raw=enc:DecompressBuffer(packed,Enum.CompressionAlgorithm.Zstd)
        assert(buffer.len(raw)==W*H*4,"unexpected Shop S2 atlas dimensions")
        stage="Allocate"
        local sz=Vector2.new(W,H)
        sheet=assert(game:GetService("AssetService"):CreateEditableImage({Size=sz}),"editable image budget")
        stage="Write"
        sheet:WritePixelsBuffer(Vector2.zero,sz,raw)
        -- One diagnostic per Play session; no per-frame work or network.
        -- Do not treat an unavailable readback API as an upload failure.
        local read,exact=pcall(function()
            local pixels=sheet:ReadPixelsBuffer(Vector2.zero,sz)
            return buffer.tostring(pixels)==buffer.tostring(raw)
        end)
        check=read and (exact and "Exact" or "Mismatch") or "Unavailable"
        stage="Content"
        return assert(Content.fromObject(sheet))
    end)
    if ok then
        content=value
        state="Ready"
    else
        state="Fallback:"..stage
        if sheet then sheet:Destroy(); sheet=nil end
        warn("[Shop S2] Atlas "..stage.." unavailable; using native icons.")
    end
    return content
end
function shop.mount(host,key,zIndex)
    local r=rects[key]
    if r and load() then
        local label=Instance.new("ImageLabel")
        local ok=pcall(function()
            label.Name="ShopArt_"..key
            label.AnchorPoint=Vector2.new(.5,.5)
            label.Position=UDim2.fromScale(.5,.5)
            label.Size=UDim2.fromScale(1,1)
            label.ZIndex=zIndex or 2
            label.Active=false
            label.Selectable=false
            label.BackgroundTransparency=1
            label.BorderSizePixel=0
            label.ScaleType=Enum.ScaleType.Fit
            label.ImageContent=content
            label.ImageRectOffset=Vector2.new(r[1],r[2])
            label.ImageRectSize=Vector2.new(r[3],r[4])
            label:SetAttribute("ShopArtKey",key)
            label:SetAttribute("ShopArtSource","Atlas")
            label.Parent=host
        end)
        if ok then
            if not seen[key] then seen[key]=true; record() end
            return label
        end
        label:Destroy()
        warn("[Shop S2] Cannot bind "..key.."; using native icon.")
    end
    if r and not missed[key] then missed[key]=true; record() end
    local native=fallback.mount(host,key,zIndex)
    native:SetAttribute("ShopArtKey",key)
    native:SetAttribute("ShopArtSource",r and "Fallback" or "Native")
    return native
end
return table.freeze(shop)
