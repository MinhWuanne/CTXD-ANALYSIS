local EffFireball = class("EffFireball", BattleCls.CEffParaCurve)

function EffFireball:Init()
    local FILE = "Data/Art/DragonBones/battle/others/fireball/redyuangong.xml"
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(FILE)
    node:SetDragonBones("export/huoqiu/faqiu")
    local scale = 1 / (ResScaleTable[FILE] or 1)
    node:SetLocalScale(cc.p(scale, scale))

    BattleCls.CEffParaCurve.Init(self, node, 1500, false, false, 0.1)
end

function EffFireball:Update(delta)
    if nil ~= self.streak then
        self.streak:GetNode():SetLocalPos(self:GetNode():GetLocalPos())
    end

    BattleCls.CStageEffectDisplay.Update(self, delta)
end

function EffFireball:OnFlyStart_()
    self.node:Play()

    BattleCls.CEffParaCurve.OnFlyStart_(self)

    local node = display.newParticle()
    node:SetFileInfo("Data/Art/Particle/battle/streak.particle")
    node:SetParticle("streak_spark")

    self.streak = BattleCls.CStageEffectDisplay.new()
    self.streak:Init(node)

    self.streak:GetNode():SetLocalPos(self:GetNode():GetLocalPos())
    BattleStage.AddStageEffect(self.streak, 2)
end

function EffFireball:OnFlyOver_()
    self.node:Stop()

    BattleStage.ShakeScreen(BattleConstants.ShakeScreenAmplitude.MIDDLE)

    self.streak:GetNode():StopSystem()
    DelayCallMgr.DelayCall(function()
        BattleStage.RemoveStageEffect(self.streak, true)
        self.streak = nil 
    end, 5)

    local FILE = "Data/Art/DragonBones/battle/others/fireball/redyuangong.xml"
    BattleEffectResLoader.PreloadDragonBones(FILE)
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(FILE)
    node:SetDragonBones("export/shouji/shouji")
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

return EffFireball