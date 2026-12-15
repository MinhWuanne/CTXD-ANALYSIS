local DispHero = class("DispHero", BattleCls.CDispAvatar)

DispHero.UI_ULT_SKILL_CASTING_HEIGHT = 110
DispHero.UI_DIALOG_HEIGHT = 80

function DispHero:Init(owner, actionPath, actionFileName, idleActionEnabled)
    BattleCls.CDispAvatar.Init(self, owner, actionPath, actionFileName, BattleConstants.AvatarType.HERO, BattleConstants.TroopType.NONE, -1, idleActionEnabled)
    self:SetAutoCreateAndDisposeLayers(false)
    
    self.autoSortChildren = true

    self.uiDialog = nil

    self.defaultScale = cc.p(1, 1)
end

function DispHero:Dispose()
    if nil ~= self.uiDialog then
        BattleStage.RemoveDialogBubbleUI(self.uiDialog)
        self.uiDialog:Dispose()
        self.uiDialog = nil
    end

    self.actionStreakParams = nil

    self.defaultScale = nil

    local actionFile = self.actionPath .. self.actionFileName .. ".action"

    BattleCls.CDispAvatar.Dispose(self)

    BattleEffectResLoader.FreeAction(actionFile)
end

function DispHero:Update(dalta)
    BattleCls.CDispAvatar.Update(self, dalta)

    if self.actionStreakParams and self.posUpdated then
        self:UpdateActionStreak(delta)
    end
end

------------------------------------------------

function DispHero:SetActionStreakEnabled(enable, deltaDist, color, alpha, fadeOutDuration)
    if enable then
        self.actionStreakParams = {}
        self.actionStreakParams.deltaDist = deltaDist or 40
        self.actionStreakParams.color = color or nil
        self.actionStreakParams.alpha = alpha or 127
        self.actionStreakParams.fadeOutDuration = fadeOutDuration or 0.5
        self.actionStreakParams.perPos = self.avatarNode:GetWorldPosSandbox()

    else
        self.actionStreakParams = nil
    end
end

function DispHero:UpdateActionStreak(delta)
    local displacement = cc.pSub(self.avatarNode:GetWorldPosSandbox(), self.actionStreakParams.perPos)
    local distance = cc.pGetLength(displacement)
    local stepNum = math.floor(distance / self.actionStreakParams.deltaDist)
    if stepNum > 100 then stepNum = 100 end
    local deltaDisplacement = cc.pMul(displacement, 1 / stepNum)
    local curPos

    local i = 1
    while i <= stepNum do
        curPos = cc.pAdd(self.actionStreakParams.perPos, deltaDisplacement)
        self.actionStreakParams.perPos.x = curPos.x
        self.actionStreakParams.perPos.y = curPos.y
        
        local node = BattleMgrCur.wolfNodePool:GetNode(BattleConstants.NodeType.ACTION)

        if (BattleConstants.AvatarActionType.IDLE == self.actionName and not self.idleActionEnabled) then
            node:SetFileInfo("Data/Art/Action/role/role_idle_frame.action")
            node:SetAction(self.actionFileName .. "_" .. BattleConstants.AvatarActionType.IDLE .. "_" .. self.dir)
        else
            node:SetFileInfo(self.actionPath .. self.actionFileName .. ".action")
            node:SetAction(self.actionName .. "_" .. self.dir)
        end

        node:GotoKey(self.action:GetKey(), false)
        node:Stop()

        local streak = BattleCls.CBattlefieldDisplay.new()
        streak:Init(node)

        BattleStage.AddNodeToUnitLayer(streak, true)
        streak:SetWorldPosSandbox(curPos)
        streak:SetScaleSandbox(self.avatarNode:GetScaleSandbox())

        if self.actionStreakParams.color then
            streak:SetColor(self.actionStreakParams.color)
        else
            streak:SetAlpha(self.actionStreakParams.alpha)
        end

        streak:FadeOut(self.actionStreakParams.fadeOutDuration, function()
            BattleStage.RemoveNodeFromUnitLayer(streak, true)
        end)

        i = i + 1
    end
end

------------------------------------------------

function DispHero:PrepareSkill(skillInfo, skillType, callback)
    local function ZoomIn(callback)
        local zoomIn = wolf.DoScaleTo:Create(BattleHelper.GetDoActionDuration(0.1), self:GetDefaultScale() * 1.3)
        self:GetAvatarNode():RunAction(zoomIn, {BattleConstants.WolfActionType.SCALE}, callback)
    end

    local function PlaySkillPrepare(callback)
        self:PlaySkillPrepare(callback)
    end

    local function ShowSkillName(callback)
        local textNode

        if BattleConstants.SkillType.TRIGGER == skillType and BattleHelper.IsTreasureTriggerSkill(skillInfo.skillId) then
            textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.SKILL_NAME_WITH_PIC)
            textNode:Show(self:GetShowTextPos(), skillInfo.skillName, "treasure", skillInfo.skillPic, nil, 2, self, nil)
        
        elseif BattleConstants.SkillType.TRIGGER == skillType and BattleHelper.IsSuitTriggerSkill(skillInfo.skillId) then
            textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.SKILL_NAME_WITH_PIC)
            textNode:Show(self:GetShowTextPos(), skillInfo.skillName, "suit", skillInfo.skillPic, {
                ["lv"] = BattleHelper.GetSuitTriggerSkillLv(skillInfo.skillId)
            }, 2, self, nil)
        
        else
            textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.SKILL_NAME)
            textNode:Show(self:GetShowTextPos(), skillInfo.skillName, 2, self, nil)
        end

        if nil ~= callback then DelayCallMgr.DelayCall(callback, 0.3) end
    end

    local function PlaySkillSound(callback)
        AudioMgr.PlaySound("skill", false, true)
        
        if nil ~= callback then callback() end
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    if BattleConstants.SkillType.ULTIMATE == skillType then
        table.insert(funcs, {ZoomIn})
    end
    if BattleConstants.SkillType.ULTIMATE ~= skillType then
         table.insert(funcs, {ShowSkillName})
    end
    if BattleConstants.SkillType.ORDINARY == skillType and not skillInfo.useSkillAction then
        table.insert(funcs, {PlaySkillSound})
    end
    if nil ~= skillInfo.prepare and true == skillInfo.prepare.actionSkillPrepare then
        table.insert(funcs, {PlaySkillPrepare})
    end
    
    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function DispHero:ReleaseSkill(skillInfo, skillType, targetLoc, onReleasingFunc, callback)
    if  BattleConstants.SkillType.ULTIMATE == skillType or
        (BattleConstants.SkillType.ORDINARY == skillType and skillInfo.useSkillAction) or
        (BattleConstants.SkillType.TRIGGER == skillType and skillInfo.useSkillAction) or
        BattleConstants.SkillType.EIGHT_DIAGRAMS == skillType
    then
        self:PlaySkill(onReleasingFunc, callback)

    elseif BattleConstants.SkillType.ORDINARY == skillType then
        if BattleConstants.TROOP_LOC_NONE ~= targetLoc and true ~= skillInfo.useSkillAction then
            if  self.owner.owner:GetData().isRangeTroop or
                BattleConstants.ShotType.ARROW ~= BattleConfig.GetShootType(self.owner.owner:GetData().heroPic)
            then
                self:OrdiaraySkillRangeAttack(targetLoc, onReleasingFunc, callback)
            else
                self:OrdiaraySkillCloseAttack(targetLoc, onReleasingFunc, callback)
            end
        else
            if nil ~= onReleasingFunc then onReleasingFunc() end
            if nil ~= callback then callback() end
        end
    
    else
        if nil ~= onReleasingFunc then onReleasingFunc() end
        if nil ~= callback then callback() end
    end
end

function DispHero:FinishSkill(skillInfo, skillType, callback)
    local function ZoomOut(callback)
        local zoomOut = wolf.DoScaleTo:Create(BattleHelper.GetDoActionDuration(0.1), self:GetDefaultScale())
        self:GetAvatarNode():RunAction(zoomOut, {BattleConstants.WolfActionType.SCALE}, callback)
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    if BattleConstants.SkillType.ULTIMATE == skillType then
        table.insert(funcs, {ZoomOut})
    end
    
    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

------------------------------------------------

function DispHero:OrdiaraySkillCloseAttack(targetLoc, onAttackingFunc, callback)
    local targetTroopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(targetLoc)
    assert(nil ~= targetTroopEntity, BattleConfig.ConverLoc2MiniLoc(targetLoc))

    local funcChain = FuncChainMgr.GetFuncChain()
    
    local function MoveToTarget(callback)
        local targetPos = targetTroopEntity:GetDisplay():GetHero():GetWorldPosSandbox()
        if BattleConstants.Side.ATT == self.owner:GetSide() then
            targetPos.y = targetPos.y - 100
        elseif BattleConstants.Side.DEF == self.owner:GetSide() then
            targetPos.y = targetPos.y + 100
        end
        
        self.owner:AvatarOutOfFormation(self, true)
        self:PlayMove(targetPos, 0.1, nil, nil, true, false, callback)
    end
    
    local function Attack(callback)
        self:PlayCloseAttack(onAttackingFunc, callback)
    end
    
    local function MoveBack(callback)
        local targetPos = self.owner:GetAvatarPosInFormation(self)
        self:PlayMove(targetPos, 0.1, nil, nil, true, false, function()
            self.owner:AvatarInFormation(self)
            if nil ~= callback then callback() end
        end)
    end
    
    funcChain:PushFunc(MoveToTarget)
    funcChain:PushFunc(Attack)
    funcChain:PushFunc(MoveBack)
    funcChain:Run(callback)
end

function DispHero:OrdiaraySkillRangeAttack(targetLoc, onAttackingFunc, callback)
    local targetTroopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(targetLoc)
    assert(nil ~= targetTroopEntity, BattleConfig.ConverLoc2MiniLoc(targetLoc))

    local funcChain = FuncChainMgr.GetFuncChain()

    local function MoveToTarget(callback)
        local targetPos = targetTroopEntity:GetDisplay():GetHero():GetWorldPosSandbox()
        if BattleConstants.Side.ATT == self.owner:GetSide() then
            targetPos.y = targetPos.y - 250
        elseif BattleConstants.Side.DEF == self.owner:GetSide() then
            targetPos.y = targetPos.y + 250
        end
        
        self.owner:AvatarOutOfFormation(self, true)
        self:PlayMove(targetPos, 0.1, nil, nil, true, false, callback)
    end

    local function Attack(callback)
        self:PlayShoot( BattleConfig.GetShootType(self.owner.owner:GetData().heroPic), {}, targetTroopEntity:GetDisplay():GetWorldPosSandbox(),
                        80, 80, BattleConstants.FUNCTION_NIL, onAttackingFunc, callback)
    end

    local function MoveBack(callback)
        local targetPos = self.owner:GetAvatarPosInFormation(self)
        self:PlayMove(targetPos, 0.1, nil, nil, true, false, function()
            self.owner:AvatarInFormation(self)
            if nil ~= callback then callback() end
        end)
    end
    
    funcChain:PushFunc(MoveToTarget)
    funcChain:PushFunc(Attack)
    funcChain:PushDelay(0.3)
    funcChain:PushFunc(MoveBack)
    funcChain:Run(callback)
end

------------------------------------------------

function DispHero:EnterUltimateSkillCasting(callback)
    local effect
    if self.owner.owner:GetData().awake then
        effect = SkillEffectTable[BattleConstants.SkillType.ULTIMATE].awake
    else
        effect = SkillEffectTable[BattleConstants.SkillType.ULTIMATE].normal
    end

    self.commonUltimateSkillEffectsUpper, self.commonUltimateSkillEffectsLower =
        self:PlayEffectsByConfig(effect.part2, self.owner:GetSide(), BattleConstants.TROOP_LOC_NONE)
    self:PlayEffectsByConfig(effect.part1, self.owner:GetSide(), BattleConstants.TROOP_LOC_NONE)

    if nil ~= callback then
        DelayCallMgr.DelayCall(callback, 0.2)
    end
end

function DispHero:QuitUltimateSkillCasting(interrupted, callback)
    if nil ~= self.commonUltimateSkillEffectsUpper then
        for _, effect in pairs(self.commonUltimateSkillEffectsUpper) do
            if "number" == type(effect) then
                DelayCallMgr.CancelDelayCall(effect)
            else
                if true == effect.info.bind then
                    self:RemoveBoundEffect(BattleConstants.EffectLayer.UPPER, effect, true)
                else
                    self:RemoveUnBoundEffect(BattleConstants.EffectLayer.UPPER, effect, true)
                end
            end
        end
        self.commonUltimateSkillEffectsUpper = nil
    end
    
    if nil ~= self.commonUltimateSkillEffectsLower then
        for _, effect in pairs(self.commonUltimateSkillEffectsLower) do
            if "number" == type(effect) then
                DelayCallMgr.CancelDelayCall(effect)
            else
                if true == effect.info.bind then
                    self:RemoveBoundEffect(BattleConstants.EffectLayer.LOWER, effect, true)
                else
                    self:RemoveUnBoundEffect(BattleConstants.EffectLayer.LOWER, effect, true)
                end
            end
        end
        self.commonUltimateSkillEffectsLower = nil
    end
    
    if nil ~= callback then callback() end
end

------------------------------------------------

function DispHero:PlaySkill(onReleasingFunc, onReleaseFinishedFunc)
    if  nil == self.proxy or
        false == self.proxy:PlaySkill(onReleasingFunc, onReleaseFinishedFunc)
    then
        self.stateMachine:Telegram(BattleConstants.ChangeStateTelegram.SKILL, onReleasingFunc, onReleaseFinishedFunc)
    end
end

function DispHero:PlaySkillPrepare(onPrepareFinishedFunc)
    if  nil == self.proxy or
        false == self.proxy:PlaySkillPrepare(onPrepareFinishedFunc)
    then
        self.stateMachine:Telegram(BattleConstants.ChangeStateTelegram.SKILL_PREPARE, onPrepareFinishedFunc)
    end
end

------------------------------------------------

function DispHero:ChangeStateSkill_(onReleasingFunc, onReleaseFinishedFunc)
    self.stateMachine:ChangeState(BattleMgr.IStateSkill, onReleasingFunc, onReleaseFinishedFunc)
    self:NoticeOwnerTroopNotIdle_()
end

function DispHero:SkipSkill_(onReleasingFunc, onReleaseFinishedFunc)
    BattleMgr.IStateSkill.Skip(self, onReleasingFunc, onReleaseFinishedFunc)
end

function DispHero:ChangeStateSkillPrepare_(onPrepareFinishedFunc)
    self.stateMachine:ChangeState(BattleMgr.IStateSkillPrepare, onPrepareFinishedFunc)
    self:NoticeOwnerTroopNotIdle_()
end

function DispHero:SkipSkillPrepare_(onPrepareFinishedFunc)
    BattleMgr.IStateSkillPrepare.Skip(self, onPrepareFinishedFunc)
end

------------------------------------------------

function DispHero:Dialog(content, callback)
    if nil == self.uiDialog then
        local troop = self.owner.owner:GetData()
        
        self.uiDialog = BattleCls.CDialogBubbleUI.new()
        self.uiDialog:Init({pic = troop.heroPic, quality = troop.aptitude})

        self:AddChild(self.uiDialog)

        BattleStage.AddDialogBubbleUI(self.uiDialog)
    end

    self.uiDialog:SetHeight(130 * self:GetDefaultScale())
    self.uiDialog:Dialog(content, callback)
end

function DispHero:ShutUp()
    if nil ~= self.uiDialog then
        self.uiDialog:ShutUp()
    end
end

------------------------------------------------

function DispHero:GetShowTextPos()
    return self:GetPosScreen(nil, 130)
end

------------------------------------------------

function DispHero:HeroShow(callback)
    self:PlayEffectsByConfig(SkillEffectTable.heroShow)

    self:SetHeight(200)

    self:ChangeHeight(0, 0.15, nil, nil, function()
        if nil ~= callback then
            DelayCallMgr.DelayCall(callback, 1)
        end
    end)

end

------------------------------------------------

function DispHero:BeatBackAttack(target, attackTime, callback)
    local function OnAttackFinished()
        self.avatarNode:SetUpdateTimer(1)
        if nil ~= callback then
            callback()
        end
    end

    local function MoveToTargetFront(duration, callback)
        local targetPos
        if nil ~= target.moveInfo.targetPos then
            targetPos = cc.p(target.moveInfo.targetPos.x, target.moveInfo.targetPos.y)
        else
            targetPos = target:GetPosSandbox()   
        end
        if 1 == target.dir then
            targetPos.y = targetPos.y + 80
        elseif 5 == target.dir then
            targetPos.y = targetPos.y - 80
        end

        self:PlayMove(targetPos, duration, nil, nil, false, false, callback)
    end

    local function Attack(time, callback)
        local backDist
        local function OnAttacking()
            if 1 == time then
                backDist = math.random(140, 160)
            else
                backDist = math.random(80, 100)
            end

            target:OnBeatBackAttack(self, backDist)
        end
        local function OnAttacked()
            self.avatarNode:SetUpdateTimer(1)
            if nil ~= callback then callback() end
        end

        self:PlayCloseAttack(OnAttacking, OnAttacked)
        self.avatarNode:SetUpdateTimer(3)

        AudioMgr.PlaySound("1v1", false, true)
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    for i = 1, attackTime do
        funcChain:PushFunc(MoveToTargetFront, 0.15)
        funcChain:PushFunc(Attack, i)
        funcChain:PushDelay(0.05)
    end
    funcChain:PushFunc(MoveToTargetFront, 0.05)
    funcChain:Run(OnAttackFinished)
end

function DispHero:OnBeatBackAttack(attacker, backDist)
    local function OnHittedFinished()
        self.avatarNode:SetUpdateTimer(1)
    end

    self:PlayHitted(attacker:GetPosSandbox(), 0.15, BattleConstants.HittedAnimation.BACK, {["backDist"] = backDist}, OnHittedFinished)
    self.avatarNode:SetUpdateTimer(3)
    self:PlayEffectsByConfig(SkillEffectTable.heroAttack["BeatBackAttack"].hitted, self:GetSide())
end

function DispHero:MultipleAttack(target, attackTime, callback)
    local function OnAttackFinished()
        self.avatarNode:SetUpdateTimer(1)
        if nil ~= callback then
            callback()
        end
    end

    local function AttackOnce(callback)
        self:PlayCloseAttack(function()
            target:OnMultipleAttack(self)
            BattleStage.ShakeScreen(BattleConstants.ShakeScreenAmplitude.WEAK)
        end, callback)
        self.avatarNode:SetUpdateTimer(6)

        AudioMgr.PlaySound("1v1", false, true)
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    for i = 1, attackTime do
        funcChain:PushFunc(AttackOnce)
    end
    funcChain:Run(OnAttackFinished)
end

function DispHero:OnMultipleAttack(attacker)
    self.avatarNode:SetUpdateTimer(3)

    local function OnHittedFinished()
        self.avatarNode:SetUpdateTimer(1)
    end

    self:PlayHitted(attacker:GetPosSandbox(), 0.15, BattleConstants.HittedAnimation.NONE, {}, OnHittedFinished)
    self:PlayEffectsByConfig(SkillEffectTable.heroAttack["MultipleAttack"].hitted, self:GetSide())
end

function DispHero:GatherForceAttack(target, callback)
    local function GatherForce(callback)
        local zoomIn = wolf.DoScaleTo:Create(BattleHelper.GetDoActionDuration(0.3), 1.2)
        self:RunAction(zoomIn, {BattleConstants.WolfActionType.SCALE}, callback)
    end

    local function Attack(callback)
        self.avatarNode:SetUpdateTimer(3)
        self:PlayCloseAttack(function()
            target:OnGatherForceAttack(self)
            BattleStage.ShakeScreen(BattleConstants.ShakeScreenAmplitude.STRONG)
        end, callback)
    end

    local function AttackFinish(callback)
        self.avatarNode:SetUpdateTimer(1)
        local zoomOut = wolf.DoScaleTo:Create(BattleHelper.GetDoActionDuration(0.1), 1)
        self:RunAction(zoomOut, {BattleConstants.WolfActionType.SCALE}, callback)
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFunc(GatherForce)
    funcChain:PushFunc(Attack)
    funcChain:PushFunc(AttackFinish)
    funcChain:Run(callback)
end

function DispHero:OnGatherForceAttack(attacker)
    self:PlayHitted(attacker:GetPosSandbox(), 0.15, BattleConstants.HittedAnimation.BACK, {["backDist"] = math.random(80, 100)}, OnHittedFinished)
    self:PlayEffectsByConfig(SkillEffectTable.heroAttack["GatherForceAttack"].hitted, self:GetSide())
end

------------------------------------------------

function DispHero:PlayActionSound_(actionName)
    if BattleConstants.AvatarActionType.DIE == actionName then
        if  BattleConstants.TroopType.QING_QI_BING == self.owner.type or
            BattleConstants.TroopType.HU_BAO_QI == self.owner.type or
            BattleConstants.TroopType.QI_SHE_SHOU == self.owner.type
        then
            AudioMgr.PlaySound("dieQiBing", false, true)
        else
            local troop = self.owner.owner:GetData()
            if BattleConstants.Sex.MALE == troop.heroSex then
                AudioMgr.PlaySound("dieNanBing", false, true)
            elseif BattleConstants.Sex.FEMALE == troop.heroSex then
                AudioMgr.PlaySound("dieNvBing", false, true)
            end
        end
    else
        BattleCls.CDispAvatar.PlayActionSound_(self, actionName)
    end
end

return DispHero