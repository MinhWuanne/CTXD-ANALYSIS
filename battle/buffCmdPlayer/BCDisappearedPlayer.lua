local BCDisappearedPlayer = class("BCDisappearedPlayer", BattleCls.CBCStatusPlayer)

function BCDisappearedPlayer:Init(troopEntity, buffCmd)
    self.onTroopDarkening = function(sender, darkValue, duration)
        self.blackHole:DarkenByModal(darkValue, duration)
    end
    self.onTroopLighting = function(sender, duration)
        self.blackHole:LightByModal(duration)
    end

    BattleCls.CBuffCmdAbstractPlayer.Init(self, troopEntity, buffCmd)    
end

function BCDisappearedPlayer:AddListeners_()
    BattleCls.CBuffCmdAbstractPlayer.AddListeners_(self)

    self.troopEntity:AddEventListener(BattleConstants.EventType.TROOP_DARKEN_BY_MODAL, self.onTroopDarkening)
    self.troopEntity:AddEventListener(BattleConstants.EventType.TROOP_LIGHT_BY_MODAL, self.onTroopLighting)
end

function BCDisappearedPlayer:RemoveListeners_()
    self.troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_DARKEN_BY_MODAL, self.onTroopDarkening)
    self.troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_LIGHT_BY_MODAL, self.onTroopLighting)

    BattleCls.CBuffCmdAbstractPlayer.RemoveListeners_(self)
end

function BCDisappearedPlayer:Play_(showText)
    assert(not self.played)

    BattleCls.CBCStatusPlayer.Play_(self, showText)

    self.blackHole = BattleHelper.CreateNodeByConfig(self.buffEffectsInfo.blackHole, false, self.troopEntity:GetSide())
    BattleStage.AddNodeToSky(self.blackHole, true)
    self.blackHole:SetPosSandbox(BattleConfig.GetTroopPos(self.troopEntity:GetLoc()))
    BattleHelper.PlayNodeCreatedByConfig(self.blackHole)

    self.blackHole:SetScaleSandbox(0.3)
    local zoomIn = wolf.DoScaleTo:Create(BattleHelper.GetDoActionDuration(0.6), 0.8)
    zoomIn = wolf.DoEaseBackOut:Create(zoomIn)
    self.blackHole:RunAction(zoomIn, {BattleConstants.WolfActionType.SCALE})

    self:AbsorbAvatar_(self.troopEntity:GetDisplay():GetHero())

    self.absorbSoldierDelayCalls = {}
    for _, soldier in pairs(self.troopEntity:GetDisplay():GetSoldiers()) do
        self.absorbSoldierDelayCalls[soldier] = DelayCallMgr.DelayCall(function()
            self.absorbSoldierDelayCalls[soldier] = nil
            if not soldier.dead then
                self:AbsorbAvatar_(soldier)
            end
        end, math.random() * 0.3 + DelayCallMgr.NEXT_FRAME)
    end

    self.hideTroopDelayCall = DelayCallMgr.DelayCall(function()
        self.hideTroopDelayCall = nil
        self.troopEntity:GetDisplay():FadeOut(0.3)
    end, 0.3)
end

function BCDisappearedPlayer:FadeOut_(duration, callback)
    for soldier, delayCall in pairs(self.absorbSoldierDelayCalls) do
        DelayCallMgr.CancelDelayCall(delayCall)
    end
    self.absorbSoldierDelayCalls = {}

    if nil ~= self.hideTroopDelayCall then
        DelayCallMgr.CancelDelayCall(self.hideTroopDelayCall)
        self.hideTroopDelayCall = nil
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast(
        {function(callback)
            self.blackHole:FadeOut(duration, callback)
        end},
        {function(callback)
            self:ReleaseAvatar_(self.troopEntity:GetDisplay():GetHero())
            for _, soldier in pairs(self.troopEntity:GetDisplay():GetSoldiers()) do
                self:ReleaseAvatar_(soldier)
            end
            self.troopEntity:GetDisplay():FadeIn(duration, callback)
        end},
        {BattleCls.CBCStatusPlayer.FadeOut_, self, duration})

    funcChain:Run(callback)
end


function BCDisappearedPlayer:Dispose()
    if self.played then
        for soldier, delayCall in pairs(self.absorbSoldierDelayCalls) do
            DelayCallMgr.CancelDelayCall(delayCall)
        end
        self.absorbSoldierDelayCalls = nil

        if nil ~= self.hideTroopDelayCall then
            DelayCallMgr.CancelDelayCall(self.hideTroopDelayCall)
            self.hideTroopDelayCall = nil
        end

        BattleStage.RemoveNodeFromSky(self.blackHole, true)

        self:ReleaseAvatar_(self.troopEntity:GetDisplay():GetHero())
        for _, soldier in pairs(self.troopEntity:GetDisplay():GetSoldiers()) do
            self:ReleaseAvatar_(soldier)
        end
        
        self.troopEntity:GetDisplay():StopFade()
        self.troopEntity:GetDisplay():Show()
        self.troopEntity:GetDisplay():SetAlpha(255)
    end

    self.onTroopDarkening = nil
    self.onTroopLighting = nil

    BattleCls.CBCStatusPlayer.Dispose(self)
end

function BCDisappearedPlayer:AbsorbAvatar_(avatar)
    self.troopEntity:GetDisplay():AvatarOutOfFormation(avatar, true)
    avatar:MoveInSandbox(self.blackHole:GetPosSandbox(), 0.6, "DoEaseIn", {3})
    avatar:ChangeHeight(self.blackHole:GetHeight(), 0.6, "DoEaseIn", {3})
    avatar:FadeOut(0.6)
end

function BCDisappearedPlayer:ReleaseAvatar_(avatar)
    self.troopEntity:GetDisplay():AvatarInFormation(avatar)
    avatar:StopMoveInSandbox()
    avatar:SetPosSandbox(self.troopEntity:GetDisplay():GetAvatarPosInFormation(avatar))
    avatar:StopChangeHeight()
    avatar:SetHeight(0)
    avatar:StopFade()
    avatar:Show()
    avatar:SetAlpha(255)
end

return BCDisappearedPlayer