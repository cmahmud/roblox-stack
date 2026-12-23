local RebirthTixArt=(function()
    local asset,texture,abandoned
    -- Bounded decoder: one Zstd frame carrying its exact 65,536-byte size.
    local encoded="__TIX_RGBA_ZSTD_BASE64__"
    local out={}
    function out.mount(parent,x,y,size)
        if not texture and not abandoned then
            local staged
            local stage="Decode"
            local ok,value=pcall(function()
                local e=game:GetService("EncodingService")
                local payload=e:DecompressBuffer(e:Base64Decode(buffer.fromstring(encoded)),Enum.CompressionAlgorithm.Zstd)
                assert(buffer.len(payload)==65536,"Unexpected pixel buffer size")
                stage="Allocate"
                local dim=Vector2.new(128,128)
                staged=assert(game:GetService("AssetService"):CreateEditableImage({Size=dim}),"Image budget")
                stage="Write"
                staged:WritePixelsBuffer(Vector2.zero,dim,payload)
                stage="Readback"
                local got,exact=pcall(function()
                    return buffer.tostring(staged:ReadPixelsBuffer(Vector2.zero,dim))==buffer.tostring(payload)
                end)
                sf:SetAttribute("RebirthArtReadback",got and (exact and "Exact" or "Mismatch") or "Unavailable")
                assert(not got or exact,"Readback disagrees")
                stage="Content"
                return assert(Content.fromObject(staged))
            end)
            if ok then
                asset=staged;texture=value
                sf:SetAttribute("RebirthArtSource","Original icon, local pixels")
                sf.Destroying:Once(function() asset:Destroy() end)
            else
                abandoned=true
                if staged then staged:Destroy() end
                sf:SetAttribute("RebirthArtSource","Native geometric fallback")
                sf:SetAttribute("RebirthArtFailure",stage)
            end
        end
        if not texture then return nil end
        local icon=Instance.new("ImageLabel")
        icon.Name="OriginalTixArt";icon.BackgroundTransparency=1
        icon.ImageContent=texture;icon.ScaleType=Enum.ScaleType.Fit
        box(icon,x,y,size,size);icon.Parent=parent
        return icon
    end
    return out
end)()
