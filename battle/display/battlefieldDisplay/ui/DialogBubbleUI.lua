local DialogBubbleUI = class("DialogBubbleUI", BattleCls.CBattlefieldDisplay)

function DialogBubbleUI:Init(picParams)
    self.ui = wolf.UnitUIMgr:CreateUITemplate("battle_hero_dialog")
    self.ui:NotReleaseByParent()
    self.ui:SetCreateRenderLayer(true)
    self.ui:SetRenderLayer(9)

    BattleCls.CBattlefieldDisplay.Init(self, self.ui, "dialog ui")

    self.scalePerspectiveEnabled = true
    self.scaleInheritParent = false

    self.uiPic = wolf.UnitUIMgr:GetUINode(self.ui, "heroPic")
    local itemData = UIicon.CreateItemData()
    itemData.mode = 1
    itemData.type = 9
    itemData.quality = picParams.aptitude
    itemData.pic = picParams.pic
    itemData.btn = false
    itemData.usename = false
    UIicon.SetItem(self.uiPic, itemData)

    self.containerDialog = wolf.UnitUIMgr:GetUINode(self.ui, "dialogs")

    self:SetAlpha(0)
    self:Hide()
end

function DialogBubbleUI:Dispose()
    self.uiPic = nil
    self.containerDialog = nil

    self.ui:LeaveParent()
    self.ui = nil

    if nil ~= self.hideDelayCall then
        DelayCallMgr.CancelDelayCall(self.hideDelayCall)
        self.hideDelayCall = nil
    end

    BattleCls.CBattlefieldDisplay.Dispose(self)
end

function DialogBubbleUI:Dialog(content, callback)
    if nil ~= self.hideDelayCall then
        DelayCallMgr.CancelDelayCall(self.hideDelayCall)
        self.hideDelayCall = nil
    end

    self.containerDialog:SetIndex(0)

    local lbl = wolf.UnitUIMgr:GetUINode(self.containerDialog:GetCurControl(), "text")
    lbl:SetTextStr(Utils.GenerateHtmlStr({content, "new_common2_24"}))
    local lblSize = lbl:GetSize()
    local contentSize = lbl:GetRichText():GetContentSize()
    if contentSize.x > lblSize.x or contentSize.y > lblSize.y then
        self.containerDialog:SetIndex(1)
        lbl = wolf.UnitUIMgr:GetUINode(self.containerDialog:GetCurControl(), "text")
        lbl:SetTextStr(Utils.GenerateHtmlStr({content, "new_common2_24"}))
    end

    self:FadeIn((255 - self:GetAlpha()) / 255 * 0.1)

    self.hideDelayCall = DelayCallMgr.DelayCall(function()
        self.hideDelayCall = nil
        
        self:FadeOut(0.2, callback)
    end, 3)
end

function DialogBubbleUI:ShutUp()
    if nil ~= self.hideDelayCall then
        DelayCallMgr.CancelDelayCall(self.hideDelayCall)
        self.hideDelayCall = nil
    end

    self:FadeOut(self:GetAlpha() / 255 * 0.2)
end

return DialogBubbleUI
