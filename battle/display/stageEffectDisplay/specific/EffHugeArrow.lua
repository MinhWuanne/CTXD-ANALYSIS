local EffHugeArrow = class("EffHugeArrow", BattleCls.CEffLine)

function EffHugeArrow:Init()
    local FILE = "Data/Art/DragonBones/battle/skill/HuoJianHongJi/huojianhongji.xml"
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(FILE)
    node:SetDragonBones("gongjian/gongjian")
    local scale = 1 / (ResScaleTable[FILE] or 1)
    node:SetLocalScale(cc.p(scale, scale))

    BattleCls.CEffLine.Init(self, node, nil, true, true)
end

function EffHugeArrow:OnFlyStart_()
    self.node:Play()

    BattleCls.CEffParaCurve.OnFlyStart_(self)
end

function EffHugeArrow:OnFlyOver_()
    self.node:Stop()

    BattleStage.ShakeScreen(BattleConstants.ShakeScreenAmplitude.MIDDLE)

    local FILE = "Data/Art/DragonBones/battle/skill/HuoJianHongJi/huojianhongji.xml"
    BattleEffectResLoader.PreloadDragonBones(FILE)
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(FILE)
    node:SetDragonBones("shouji/shouji")
    local scale = 1 / (ResScaleTable[FILE] or 1)
    node:SetLocalScale(cc.p(scale, scale))

    local hitted = BattleCls.CBattlefieldDisplay.new()
    hitted:Init(node)

    hitted:SetPosSandbox(self.targetWorldPosSandbox)
    hitted:SetHeight(self.targetHeight)
    BattleStage.AddNodeToSky(hitted, true)

    node:AddEventLua(Evt.Evt_Core_DB_COMPLETE, function()
        BattleStage.RemoveNodeFromSky(hitted, true)
        BattleEffectResLoader.FreeDragonBones(FILE)
    end)
    node:Play()

    BattleCls.CEffParaCurve.OnFlyOver_(self)
end

return EffHugeArrow