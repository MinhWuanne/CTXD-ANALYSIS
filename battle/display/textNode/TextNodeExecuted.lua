local TextNodeExecuted = class("TextNodeExecuted", BattleCls.CTextNode)

function TextNodeExecuted:Init()
    BattleCls.CTextNode.Init(self, "battle_text_executed")

    self.dragonbones = wolf.UnitUIMgr:GetUINode(self.node, "img_executed"):GetImage():GetDragonBones()
    self.dragonbones:Stop()
end

function TextNodeExecuted:Dispose()
    self.dragonbones = nil

    BattleCls.CTextNode.Dispose(self)
end

function TextNodeExecuted:Animate_(size)
    self.dragonbones:AddEventLua(Evt.Evt_Core_DB_COMPLETE, function() self:OnAnimationFinished_() end)
    self.dragonbones:Play()
end

function TextNodeExecuted:StopAnimate_()
    self.dragonbones:Stop()
end

return TextNodeExecuted