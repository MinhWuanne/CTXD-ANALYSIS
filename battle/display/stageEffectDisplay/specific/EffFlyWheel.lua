local EffFlyWheel = class("EffFlyWheel", BattleCls.CEffParaCurve)

function EffFlyWheel:Init(paraRate)
    local FILE = "Data/Art/DragonBones/battle/skill/LuoChaDuanHun/sunshangxiang.xml"
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(FILE)
    node:SetDragonBones("blue/blue")
    local scale = 1 / (ResScaleTable[FILE] or 1)
    node:SetLocalScale(cc.p(scale, scale))

    BattleCls.CEffParaCurve.Init(self, node, 1200, false, false, paraRate)
end

function EffFlyWheel:OnFlyStart_()
    self.node:Play()

    BattleCls.CEffParaCurve.OnFlyStart_(self)

    local STREAK_FADEOUT_DURATION = 1.2
    local motionStreak = wolf.DisplayMotionStreak:Create(STREAK_FADEOUT_DURATION, 0.1, 20, cc.c3b(104, 160, 255), "Data/Art/Frame/battle/other/streak.png")
    self.streak = BattleCls.CEffStreak.new()
    self.streak:Init(motionStreak, self, STREAK_FADEOUT_DURATION)
    self.streak.node:SetLocalPos(self:GetNode():GetLocalPos())
    self.streak:Start()
end

function EffFlyWheel:OnFlyOver_()
    self.node:Stop()

    BattleStage.ShakeScreen(BattleConstants.ShakeScreenAmplitude.MIDDLE)

    self.streak:Over(true)

    local FILE = "Data/Art/DragonBones/battle/skill/LuoChaDuanHun/sunshangxiang1.xml"
    BattleEffectResLoader.PreloadDragonBones(FILE)
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(FILE)
    node:SetDragonBones("export/shouji1/shouji1")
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

return EffFlyWheel