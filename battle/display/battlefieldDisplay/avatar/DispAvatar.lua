local DispAvatar = class("DispAvatar", BattleCls.CDispVehicleAdapter, BattleCls.CBattlefieldDisplayEffectExtend)

function DispAvatar:Init(owner, actionPath, actionFileName, avatarType, soldierType, soldierIdx, idleActionEnabled)
    BattleCls.CDispVehicleAdapter.Init(self, nil, "Avatar " .. (soldierIdx or "Hero"), 1, 100000, 100000)
    self:SetVehicleEnabled(false)

    self.owner = owner

    self.proxy = nil

    self.stateMachine = BattleCls.CStateMachine.new(self)

    self.avatarType = avatarType
    if BattleConstants.AvatarType.SOLDIER == self.avatarType then
        self.soldierIdx = soldierIdx
        self.soldierType = soldierType
    else
        self.soldierIdx = -1
        self.soldierType = BattleConstants.TroopType.NONE
    end
    
    self.action = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.ACTION)
    self.actionPath = actionPath
    self.actionFileName = actionFileName

    self.action:SetFileInfo(self.actionPath .. self.actionFileName .. ".action")

    self.avatarNode = BattleCls.CBattlefieldDisplay.new()
    self.avatarNode:Init(self.action, "avatar")

    self.avatarNode.scalePerspectiveEnabled = false

    self:AddChild(self.avatarNode)

    BattleCls.CBattlefieldDisplayEffectExtend.Init(self, true)

    self.moveSpeed = BattleConfig.GetAvatarMoveSpeed(self.avatarType, self.soldierType)

    self.dir = -1
    self.dirDefault = -1

    if BattleConstants.Side.ATT == self:GetSide() then
        self.dirDefault = 1
    elseif BattleConstants.Side.DEF == self:GetSide() then
        self.dirDefault = 5
    end

    self:ResetDir()

    self.dead = false
    self.deadProxy = nil

    self.defaultScale = cc.p(1, 1)

    if nil == idleActionEnabled then idleActionEnabled = true end
    self.idleActionEnabled = idleActionEnabled
    self.usingStatic = false

    self:ChangeStateIdle_()
    if BattleConstants.AvatarType.HERO == avatarType and BattleConstants.BattleType.SimNew == BattleMgr.battleType then
        self:AddModelButton()
    end
end

function DispAvatar:Dispose()
    self:RemoveChild(self.avatarNode)
    local node = self.action:GetChildByName("hero_btn")
    if node then
        node:LeaveParent()
        node:UnActive()
    end
    self.avatarNode:Dispose()
    self.avatarNode = nil

    self.actionPath = nil
    self.actionFileName = nil

    self.stateMachine:Dispose()
    self.stateMachine = nil
    
    self.owner = nil 
    
    self.proxy = nil 

    self.dir = nil
    self.dirDefault = nil

    self.dead = nil
    if nil ~= self.deadProxy then
        self.deadProxy:SetAvatar(nil)
        self.deadProxy = nil
    end

    self.defaultScale = nil

    self.idleActionEnabled = nil
    self.usingStatic = nil

    BattleCls.CBattlefieldDisplayEffectExtend.Dispose(self)
    BattleCls.CDispVehicleAdapter.Dispose(self)
end

function DispAvatar:Update(delta)
    self.stateMachine:Update(delta)

    BattleCls.CDispVehicleAdapter.Update(self, delta)
    BattleCls.CBattlefieldDisplayEffectExtend.Update(self, delta)
end

function DispAvatar:Show()
    BattleCls.CBattlefieldDisplay.Show(self)
    BattleCls.CBattlefieldDisplayEffectExtend.Show(self)
end

function DispAvatar:Hide()
    BattleCls.CBattlefieldDisplay.Hide(self)
    BattleCls.CBattlefieldDisplayEffectExtend.Hide(self)
end

function DispAvatar:DarkenByModal(darkValue, duration)
    BattleCls.CBattlefieldDisplay.DarkenByModal(self, darkValue, duration)
    BattleCls.CBattlefieldDisplayEffectExtend.DarkenByModal(self, darkValue, duration)
end

function DispAvatar:LightByModal(duration)
    BattleCls.CBattlefieldDisplay.LightByModal(self, duration)
    BattleCls.CBattlefieldDisplayEffectExtend.LightByModal(self, duration)
end

function DispAvatar:FadeIn(duration, callback)
    BattleCls.CBattlefieldDisplay.FadeIn(self, duration, callback)
    BattleCls.CBattlefieldDisplayEffectExtend.FadeIn(self, duration)
end

function DispAvatar:FadeOut(duration, callback)
    BattleCls.CBattlefieldDisplay.FadeOut(self, duration, callback)
    BattleCls.CBattlefieldDisplayEffectExtend.FadeOut(self, duration)
end

function DispAvatar:GetAvatarNode()
    return self.avatarNode
end

---------------------------------------------------------------

function DispAvatar:GetDir()
    return self.dir
end

function DispAvatar:SetDir(dir, alsoSetDefaultDir)
    assert(1 == dir or 5 == dir)

    if true == alsoSetDefaultDir then
        self.dirDefault = dir
    end

    if dir ~= self.dir then
        self.dir = dir
        if  BattleConstants.AvatarActionType.IDLE == self.actionName or 
            BattleConstants.AvatarActionType.MOVE == self.actionName or 
            BattleConstants.AvatarActionType.SKILL_MOVE == self.actionName
        then
            self:PlayAction_(self.actionName, nil, nil, false)
        end
    end
end

function DispAvatar:SetActionPath(actionPath)
    self.actionPath = actionPath

    if not self.action:SetFileInfo(self.actionPath .. self.actionFileName .. ".action") then
        self.action:SetFileInfo(self.actionPath .. "invisible.action")
    end
    self.usingStatic = false

    if  BattleConstants.AvatarActionType.IDLE == self.actionName or 
        BattleConstants.AvatarActionType.MOVE == self.actionName or 
        BattleConstants.AvatarActionType.SKILL_MOVE == self.actionName
    then
        self:PlayAction_(self.actionName, nil, nil, false)
    end
end

function DispAvatar:SetActionFileName(actionFileName)
    self.actionFileName = actionFileName

    local key = self.action:GetKey()
    self.action:SetFileInfo(self.actionPath .. self.actionFileName .. ".action")
    self.action:SetAction(self.actionName .. "_" .. self.dir)
    self.action:GotoKey(key)
    self.action:Play()
end

function DispAvatar:ResetDir()
    if -1 ~= self.dirDefault then
        self:SetDir(self.dirDefault)
    end
end

function DispAvatar:GetSide()
    if self.owner then
        return self.owner:GetSide()
    end

    return BattleConstants.Side.NULL
end

function DispAvatar:GetLoc()
    if self.owner then
        return self.owner:GetLoc()
    end

    return BattleConstants.TROOP_LOC_NONE
end

function DispAvatar:AddModelButton( )
    local button = wolf.UnitUIMgr:CreateUITemplate("PushButton_link", true)
    local img = wolf.UnitUIMgr:GetUINode(button, "img_test")
    local rect = self.action:GetRect()
    UIHelper.SetUISize(button,rect.w,rect.h)
    UIHelper.SetUISize(img,rect.w,rect.h)
    img:Show()
    self.action:AddChild(button)
    button:SetNodeName("hero_btn")
    button:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local data = self.owner.owner:GetData()
        print("AddModelButton")
        print(data.src_id)
        print(data.loc)
        BattleMgr.RequestTroopInfo(data.src_id)
    end)
    button:SetLocalPos(cc.p(rect.x,rect.y))
end

--------------------------------------------------------------

function DispAvatar:SetDead(dead)
    if self.dead ~= dead then
        self.dead = dead
        self:CheckAndSetProxyForDeadState_()
    end
end

function DispAvatar:CheckAndSetProxyForDeadState_()
    if self.dead and nil == self.proxy then
        if nil == self.deadProxy then
            self.deadProxy = BattleCls.CDispAvatarNoActionProxy.new()
            self.deadProxy:Init({
                BattleConstants.ChangeStateTelegram.IDLE, BattleConstants.ChangeStateTelegram.MOVE,
                BattleConstants.ChangeStateTelegram.CLOSE_ATT, BattleConstants.ChangeStateTelegram.SHOOT,
                BattleConstants.ChangeStateTelegram.DIE, BattleConstants.ChangeStateTelegram.HITTED,
                BattleConstants.ChangeStateTelegram.SKILL, BattleConstants.ChangeStateTelegram.SKILL_PREPARE
            })
            self.deadProxy:SetAvatar(self)
        end
        self.proxy = self.deadProxy
    
    elseif nil ~= self.proxy and self.deadProxy == self.proxy then
        self.proxy = nil
        self.deadProxy:SetAvatar(nil)
        self.deadProxy = nil
    end
end

--------------------------------------------------------------

function DispAvatar:SetProxy(proxy)
    if nil ~= self.proxy then
        self.proxy:SetAvatar(nil)
    end
    self.proxy = proxy
    if nil ~= self.proxy then
        self.proxy:SetAvatar(self)
    end
end

function DispAvatar:GetProxy()
    return self.proxy
end

--------------------------------------------------------------

function DispAvatar:SetDefaultScale(scale)
    self.defaultScale = cc.p(scale)
    self.avatarNode:SetScaleSandbox(self.defaultScale)
end

function DispAvatar:GetDefaultScale()
    return self.defaultScale.x
end

--------------------------------------------------------------

function DispAvatar:Jump(height, duration, callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(function(callback)
        self:ChangeHeight(height, duration / 2, "DoEaseOut", {2}, callback)
    end)
    funcChain:PushFunc(function(callback)
        self:ChangeHeight(0, duration / 2, "DoEaseIn", {2}, callback)
    end)

    funcChain:Run(callback)
end

function DispAvatar:StopJump(blockActionOverEvent)
    self:StopChangeHeight(blockActionOverEvent)
    self:SetHeight(0)
end

--------------------------------------------------------------

function DispAvatar:PlayIdle()
    if  nil == self.proxy or 
        false == self.proxy:PlayIdle()
    then
        self.stateMachine:Telegram(BattleConstants.ChangeStateTelegram.IDLE)
    end
end

function DispAvatar:PlayMove(targetPos, duration, ease, easeParams, playMoveAction, skillingMove, onArrivedFunc, ...)
    if  nil == self.proxy or
        false == self.proxy:PlayMove(targetPos, duration, ease, easeParams, playMoveAction, skillingMove, onArrivedFunc, ...)
    then
        self.stateMachine:Telegram(BattleConstants.ChangeStateTelegram.MOVE, targetPos, duration, ease, easeParams, playMoveAction, skillingMove, onArrivedFunc, ...)
    end
end

function DispAvatar:PlayCloseAttack(onAttackingFunc, onAttackFinishedFunc)
    if  nil == self.proxy or
        false == self.proxy:PlayCloseAttack(onAttackingFunc, onAttackFinishedFunc)
    then
        self.stateMachine:Telegram(BattleConstants.ChangeStateTelegram.CLOSE_ATT, onAttackingFunc, onAttackFinishedFunc)
    end
end

function DispAvatar:PlayShoot(shotType, shotParams, targetWorldPosSandbox, targetHeight, fromHeight, onShootingFunc, onShootFinishedFunc, onHittingFunc)
    if  nil == self.proxy or
        false == self.proxy:PlayShoot(shotType, shotParams, targetWorldPosSandbox, targetHeight, fromHeight, onShootingFunc, onShootFinishedFunc, onHittingFunc)
    then
        self.stateMachine:Telegram(BattleConstants.ChangeStateTelegram.SHOOT, shotType, shotParams, targetWorldPosSandbox, targetHeight, fromHeight, onShootingFunc, onShootFinishedFunc, onHittingFunc)
    end
end

function DispAvatar:PlayDie(attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
    if  BattleConstants.TroopType.TOU_SHI_CHE == self.soldierType or
        BattleConstants.TroopType.YUN_SHU_DUI == self.soldierType or
        BattleConstants.TroopType.JING_YING_YUN_SHU_DUI == self.soldierType
    then
        dieAnimation = BattleConstants.DieAnimation.NONE
    end

    if  nil == self.proxy or
        false == self.proxy:PlayDie(attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
    then
        self.stateMachine:Telegram(BattleConstants.ChangeStateTelegram.DIE, attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
    end

    self:SetDead(true)
end

function DispAvatar:PlayRevive(onRevivedFunc, ...)
    if  nil == self.proxy or
        false == self.proxy:PlayRevive(onRevivedFunc, ...)
    then
        self.stateMachine:Telegram(BattleConstants.ChangeStateTelegram.REVIVE, onRevivedFunc, ...)
    end

    self:SetDead(false)
end

function DispAvatar:PlayHitted(attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
    if BattleConstants.TroopType.TOU_SHI_CHE == self.soldierType then
        if BattleConstants.HittedAnimation.BACK == hittedAnimation then
            hittedAnimationParams = {backDist = math.random(0, 10)}
        elseif BattleConstants.HittedAnimation.FLY == hittedAnimation then
            hittedAnimationParams = {backDist = math.random(0, 10), height = 0}
        end
    end

    if  nil == self.proxy or
        false == self.proxy:PlayHitted(attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
    then
        self.stateMachine:Telegram(BattleConstants.ChangeStateTelegram.HITTED, attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
    end
end

----------------------------------------------------------------

function DispAvatar:PlayAction_(actionName, eventCallback, overCallback, playSound)
    self:StopAction_()

    self.actionName = actionName

    local function OnOver()
        self.action:RemoveEventLua(Evt.Evt_Core_Action_Key_Event)
        self.action:RemoveEventLua(Evt.Evt_Core_Action_Over)

        if nil ~= overCallback then
            overCallback()
        end
    end

    if false ~= playSound then
        self:PlayActionSound_(self.actionName)
    end

    if (BattleConstants.AvatarActionType.IDLE == self.actionName and not self.idleActionEnabled) then
        if not self.usingStatic then
            self.action:SetFileInfo("Data/Art/Action/role/role_idle_frame.action")
            self.usingStatic = true
        end

        self.action:SetAction(self.actionFileName .. "_" .. BattleConstants.AvatarActionType.IDLE .. "_" .. self.dir)
        self.action:Stop()

    else
        if self.usingStatic then
            if not self.action:SetFileInfo(self.actionPath .. self.actionFileName .. ".action") then
                self.action:SetFileInfo(self.actionPath .. "invisible.action")
            end
            self.usingStatic = false
        end
        
        if self.action:SetAction(self.actionName .. "_" .. self.dir) then
            if nil ~= eventCallback then
                self.action:AddEventLua(Evt.Evt_Core_Action_Key_Event, eventCallback)
            end
            self.action:AddEventLua(Evt.Evt_Core_Action_Over, OnOver)

            self.action:Play()

            if  (BattleConstants.AvatarActionType.IDLE == self.actionName and self.idleActionEnabled) or
                BattleConstants.AvatarActionType.MOVE == self.actionName
            then
                self.action:GotoKey(math.random(0, 15), true)
            end

            if (BattleConstants.AvatarActionType.IDLE == self.actionName and self.idleActionEnabled) then
                self.avatarNode:SetUpdateTimerKeeping(true)
            else
                self.avatarNode:SetUpdateTimerKeeping(false)
            end
        
        else
            OnOver()
        end
    end
end

function DispAvatar:StopAction_()
    if BattleConstants.AvatarActionType.NONE ~= self.actionName then
        if self.action:IsPlay() then
            self.action:Stop()
        end

        self.action:RemoveEventLua(Evt.Evt_Core_Action_Key_Event)
        self.action:RemoveEventLua(Evt.Evt_Core_Action_Over)

        self.actionName = BattleConstants.AvatarActionType.NONE
    end  
end

function DispAvatar:SetAvatarIdleAction(enable)
    if enable ~= self.idleActionEnabled then
        self.idleActionEnabled = enable

        if BattleConstants.AvatarActionType.IDLE == self.actionName then
            self:PlayAction_(BattleConstants.AvatarActionType.IDLE)
        end
    end
end

function DispAvatar:PlayActionSound_(actionName)
end

function DispAvatar:PlayMove_(targetPos, duration, ease, easeParams, playMoveAction, skillingMove, callback)
    if duration < 0 then
        duration = cc.pGetLength(cc.pSub(self:GetPosSandbox(), targetPos)) / (self.moveSpeed * duration * -1)
    end

    if 0 ~= duration then
        self:MoveInSandbox(targetPos, duration, ease, easeParams, callback)

        if true == playMoveAction then
            if targetPos.y > self:GetPosSandbox().y then
                self:SetDir(1)
            else
                self:SetDir(5)
            end
            if true == skillingMove then
                self:PlayAction_(BattleConstants.AvatarActionType.SKILL_MOVE)
            else
                self:PlayAction_(BattleConstants.AvatarActionType.MOVE)
            end
        end

    else
        self:SetPosSandbox(targetPos)

        if nil ~= callback then callback() end
    end
end

function DispAvatar:StopMove_(blockActionOverEvent, stopMoveAction)
    self:StopMoveInSandbox(blockActionOverEvent)  

    if true == stopMoveAction and BattleConstants.AvatarActionType.MOVE == self.actionName then
        self:StopAction_()
    end
end

---------------------------------------------------------------

function DispAvatar:NoticeOwnerTroopNotIdle_()
    if self.owner then
        self.owner.allAvatarsIdle = false
    end
end

---------------------------------------------------------------

function DispAvatar:ChangeStateIdle_()
    self.stateMachine:ChangeState(BattleMgr.IStateIdle)
end

function DispAvatar:SkipIdle_()
    BattleMgr.IStateIdle:Skip(self)
end

---------------------------------------------------------------

function DispAvatar:ChangeStateMove_(targetPos, duration, ease, easeParams, playMoveAction, skillingMove, onArrivedFunc, ...)
    self.stateMachine:ChangeState(BattleMgr.IStateMove, targetPos, duration, ease, easeParams, playMoveAction, skillingMove, onArrivedFunc, ...)
    self:NoticeOwnerTroopNotIdle_()
end

function DispAvatar:SkipMove_(targetPos, duration, ease, easeParams, playMoveAction, skillingMove, onArrivedFunc, ...)
    BattleMgr.IStateMove:Skip(self, targetPos, duration, ease, easeParams, playMoveAction, skillingMove, onArrivedFunc, ...)
end

---------------------------------------------------------------

function DispAvatar:ChangeStateCloseAttack_(onAttackingFunc, onAttackFinishedFunc)
    self.stateMachine:ChangeState(BattleMgr.IStateCloseAttack, onAttackingFunc, onAttackFinishedFunc)
    self:NoticeOwnerTroopNotIdle_()
end

function DispAvatar:SkipCloseAttack_(onAttackingFunc, onAttackFinishedFunc)
    BattleMgr.IStateCloseAttack:Skip(self, onAttackingFunc, onAttackFinishedFunc)
end

---------------------------------------------------------------

function DispAvatar:ChangeStateShoot_(shotType, shotParams, targetWorldPosSandbox, targetHeight, fromHeight, onShootingFunc, onShootFinishedFunc, onHittingFunc)
    self.stateMachine:ChangeState(BattleMgr.IStateShoot, shotType, shotParams, targetWorldPosSandbox, targetHeight, fromHeight, onShootingFunc, onShootFinishedFunc, onHittingFunc)
    self:NoticeOwnerTroopNotIdle_()
end

function DispAvatar:SkipShoot_(shotType, targetWorldPosSandbox, targetHeight, fromHeight, onShootingFunc, onShootFinishedFunc, onHittingFunc)
    BattleMgr.IStateShoot:Skip(self, shotType, targetWorldPosSandbox, targetHeight, fromHeight, onShootingFunc, onShootFinishedFunc, onHittingFunc)
end

---------------------------------------------------------------

function DispAvatar:ChangeStateDie_(attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
    self.stateMachine:ChangeState(BattleMgr.IStateDie, attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
    self:NoticeOwnerTroopNotIdle_()
end

function DispAvatar:SkipDie_(attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
    BattleMgr.IStateDie:Skip(self, attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
end

---------------------------------------------------------------

function DispAvatar:ChangeStateRevive_(onRevivedFunc, ...)
    self.stateMachine:ChangeState(BattleMgr.IStateRevive, onRevivedFunc, ...)
    self:NoticeOwnerTroopNotIdle_()
end

function DispAvatar:SkipRevive_(onRevivedFunc, ...)
    BattleMgr.IStateRevive:Skip(self, onRevivedFunc, ...)
end

---------------------------------------------------------------

function DispAvatar:ChangeStateHitted_(attackerPos, freezeDuration, hittedAnimation, onHitFinishedFunc, ...)
    self.stateMachine:ChangeState(BattleMgr.IStateHitted, attackerPos, freezeDuration, hittedAnimation, onHitFinishedFunc, ...)
    self:NoticeOwnerTroopNotIdle_()
end

function DispAvatar:SkipHitted_(attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
    BattleMgr.IStateHitted:Skip(self, attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
end

return DispAvatar
