local BattleBuffsUI = class("BattleBuffsUI")

function BattleBuffsUI:ctor(panel, side)
    self.panel = panel
    self.panel.box = wolf.UnitUIMgr:GetUINode(self.panel, "box")

    self.panel.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:OnItemShow_(event) end)

    self.side = side

    self.panel:Hide()
end

function BattleBuffsUI:Dispose()
    self.panel = nil

    self.side = nil
end

function BattleBuffsUI:Show()
    if self.panel:IsVisible() then return end

    self.panel.box:SetItemNum(#BattleScheduler.battle.sidesInfo[self.side].battleBuffs)
    self.panel.box:RemoveEventLua(Evt.Evt_Core_UI_Box_Item_Show)

    self.panel:PlayShow()
end

function BattleBuffsUI:Hide()
    if not self.panel:IsVisible() then return end

    self.panel.box:SetItemNum(0)

    self.panel:PlayHide()
end

function BattleBuffsUI:IsShow()
    return self.panel:IsVisible()
end

function BattleBuffsUI:OnItemShow_(event)
    local item = event:GetData_object()
    local index = item:GetIndex() + 1
    local ui = item:GetUIControl()

    local battleBuff = BattleScheduler.battle.sidesInfo[self.side].battleBuffs[index]

    local imgPic = wolf.UnitUIMgr:GetUINode(ui, "pic")
    local lblName = wolf.UnitUIMgr:GetUINode(ui, "name")
    local lblIntro = wolf.UnitUIMgr:GetUINode(ui, "intro")

    imgPic:SetImageInfo(battleBuff.pic)
    if battleBuff.isDeBuff then
        lblName:SetTextTemplate("new_ts4")
    else
        lblName:SetTextTemplate("new_ts2")
    end
    lblName:SetTextStr(battleBuff.name)
    lblIntro:SetTextStr(battleBuff.intro)
end

return BattleBuffsUI
