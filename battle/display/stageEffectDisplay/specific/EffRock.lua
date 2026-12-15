local EffRock = class("EffArrow", BattleCls.CEffParaCurve)

function EffRock:Init()
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.ACTION)
    node:SetFileInfo("Data/Art/Action/battle/other.action")
    node:SetAction("rock")

    BattleCls.CEffParaCurve.Init(self, node, 1500, true, false, 0.4)
end

function EffRock:OnFlyStart_()
    self.node:Play()

    BattleCls.CEffParaCurve.OnFlyStart_(self)
end

function EffRock:OnFlyOver_()
    self.node:Stop()

--    BattleStage.ShakeScreen(BattleConstants.ShakeScreenAmplitude.MIDDLE)

    local FILE = "Data/Art/DragonBones/battle/hitted/RockHitted/toushiche.xml"
    BattleEffectResLoader.PreloadDragonBones(FILE)
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(FILE)
    node:SetDragonBones("toushiche/toushiche")
    local scale = 1 / (ResScaleTable[FILE] or 1)
    node:SetLocalScale(cc.p(scale, scale))

    local hitted = BattleCls.CBattlefieldDisplay.new()
    hitted:Init(node)

    hitted:SetPosSandbox(self.targetWorldPosSandbox)
    BattleStage.AddNodeToSky(hitted, true)

    node:AddEventLua(Evt.Evt_Core_DB_COMPLETE, function()
        BattleStage.RemoveNodeFromSky(hitted, true)
        BattleEffectResLoader.FreeDragonBones(FILE)
    end)
    node:Play()

    BattleCls.CEffParaCurve.OnFlyOver_(self)
end

return EffRock