local EffArrow = class("EffArrow", BattleCls.CEffParaCurve)

function EffArrow:Init()
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.ACTION)
    node:SetFileInfo("Data/Art/Action/battle/other.action")
    node:SetAction("arrow")

    BattleCls.CEffParaCurve.Init(self, node, 1350, true, false, 0.3)
end

function EffArrow:OnFlyStart_()
    self.node:Play()

    BattleCls.CEffParaCurve.OnFlyStart_(self)
end

function EffArrow:OnFlyOver_()
    self.node:Stop()

    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.ACTION)
    node:SetFileInfo("Data/Art/Action/battle/hitted.action")
    node:SetAction("hitted3")
    node:SetLocalRotate(self.node:GetLocalRotate())

    local hitted = BattleCls.CBattlefieldDisplay.new()
    hitted:Init(node)

    hitted:SetPosSandbox(self.targetWorldPosSandbox)
    hitted:SetHeight(self.targetHeight)
    BattleStage.AddNodeToSky(hitted, true)

    node:AddEventLua(Evt.Evt_Core_Action_Over, function()
        BattleStage.RemoveNodeFromSky(hitted, true)
    end)
    node:Play()
    
    BattleCls.CEffParaCurve.OnFlyOver_(self)
end

return EffArrow