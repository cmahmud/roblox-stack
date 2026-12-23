-- Detached QA only, never embedded in the released build.
if RS:IsStudio() then
    local function levelFixture()
        local lev=sf:GetAttribute("QA_CaseQuantityLevel")
        if type(lev)~="number" or lev~=math.floor(lev) or lev<1 or lev>MAX then return end
        upgrade.model.levels.multi=lev
        if selected==2 and surface.reflow then surface.reflow(true) end
    end
    sf:SetAttribute("QA_CaseQuantityLevel",8)
    levelFixture()
    sf:GetAttributeChangedSignal("QA_CaseQuantityLevel"):Connect(levelFixture)
    sf:SetAttribute("QA_Bux",240)
end
-- Alternate place only. Never present in the reviewed main release.
if RS:IsStudio() then
    local function loadRebirthQA(scenario)
        local funds=({zero=0,below=999999999,exact=1000000000,half=1250000000,
            ["half-again"]=1250000000,large=9007199254740991})[scenario]
        if not funds then return end
        if rebirth.active then change(7) end
        local inventory=inventorySurface.rebirthData()
        table.clear(inventory.rows);table.clear(inventory.picked);table.clear(inventory._quotes)
        inventory.selected=nil;inventory._version+=1
        -- Sibling protected stacks let the reviewer distinguish lock/equip
        -- behavior without relying on live marketplace or avatar assets.
        inventory.rows[6]={id=6,name="Brasswing Mantle",search="brasswing mantle",rarity=6,art=6,
            quantity=2,value=750,locked=true,equipped=true,recent=6}
        inventory.rows[11]={id=11,name="Ember Crown",search="ember crown",rarity=7,art=4,
            quantity=1,value=837500,locked=true,equipped=false,recent=11}
        if scenario~="zero" then
            local sample=scenario=="half" or scenario=="half-again" or scenario=="large"
            inventory.rows[1]={id=1,name="Harbor Cap",search="harbor cap",rarity=1,art=1,
                quantity=1,value=sample and 250000000 or 0,locked=false,equipped=true,recent=1}
        end
        inventorySurface.rebirthChanged()
        if rebirth.count==0 then upgrade.model.levels.multi=3 end
        for _,id in ipairs({"click","luck","speed","slots"}) do upgrade.model.levels[id]=1 end
        balance=funds;tween(vv,{Value=funds},0);sf:SetAttribute("Balance",balance)
        layout()
    end
    sf:SetAttribute("QA_RebirthFixture",true)
    sf:SetAttribute("QA_RebirthScenario","idle")
    loadRebirthQA(sf:GetAttribute("QA_RebirthScenario"))
    sf:GetAttributeChangedSignal("QA_RebirthScenario"):Connect(function()
        -- snapshot keeps carried fractional and earned whole Tix on reload.
        local scenario=sf:GetAttribute("QA_".."RebirthScenario")
        if type(scenario)=="string" then loadRebirthQA(scenario) end
    end)
end
