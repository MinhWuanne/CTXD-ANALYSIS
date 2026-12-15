local EffBlueArrow = class("EffBlueArrow", BattleCls.CEffLine)

function EffBlueArrow:Init()
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.ACTION)
    node:SetFileInfo("Data/Art/Action/battle/other.action")
    node:SetAction("blue_arrow")

    BattleCls.CEffLine.Init(self, node, 2500, true, true)
end

function EffBlueArrow:OnFlyStart_()
    self.node:Play()

    BattleCls.CEffParaCurve.OnFlyStart_(self)
end

function EffBlueArrow:OnFlyOver_()
    self.node:Stop()

    BattleStage.ShakeScreen(BattleConstants.ShakeScreenAmplitude.WEAK)

    local FILE = "Data/Art/DragonBones/battle/hitted/BlueArrowHitted/shouji-xiaozhao.xml"
    BattleEffectResLoader.PreloadDragonBones(FILE)
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(FILE)
    node:SetDragonBones("export/shouji-xiaozhao/shouji-xiaozhao")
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

return EffBlueArrow