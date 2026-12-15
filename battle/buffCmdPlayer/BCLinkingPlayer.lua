local BCLinkingPlayer = class("BCLinkingPlayer", BattleCls.CBuffCmdAbstractPlayer)

function BCLinkingPlayer:Init(troopEntity, buffCmd)
    self.toTroopEntity = BattleMgrCur.troopMgr:GetTroopEntityByLoc(buffCmd.to)
    self.onToTroopDie = function(sender)
        self:HideAllLinkings_(0.5, false)
    end

    BattleCls.CBuffCmdAbstractPlayer.Init(self, troopEntity, buffCmd)    

    self.linkings = {}

    self.fromHeight = nil
    self.toHeight = nil
end

function BCLinkingPlayer:AddListeners_()
    BattleCls.CBuffCmdAbstractPlayer.AddListeners_(self)

    if self.toTroopEntity then
        self.toTroopEntity:AddEventListener(BattleConstants.EventType.TROOP_DIE, self.onToTroopDie)
    end
end

function BCLinkingPlayer:RemoveListeners_()
    if self.toTroopEntity then
        self.toTroopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_DIE, self.onToTroopDie)
    end

    BattleCls.CBuffCmdAbstractPlayer.RemoveListeners_(self)
end

function BCLinkingPlayer:CreateLinkingNode_()
    local node = BattleCls.CEffLaser.new()
    node:Init(self.buffEffectsInfo.color)

    return node
end

function BCLinkingPlayer:ShowLinking_(fromTroopEntity, duration, autoHide, autoHideDuration, onShowed)
    BattleStage.AddTroopUpModal(self.toTroopEntity:GetLoc())

    local linkingInfo = self.linkings[fromTroopEntity]
    if nil == linkingInfo then
        linkingInfo = {}
        linkingInfo.node = self:CreateLinkingNode_()
        self.linkings[fromTroopEntity] = linkingInfo

        linkingInfo.dieListener = function(sender)
            self:HideLinking_(fromTroopEntity, 0.5, false)
        end
        fromTroopEntity:AddEventListener(BattleConstants.EventType.TROOP_DIE, linkingInfo.dieListener)
    end

    if nil ~= linkingInfo.hideDelay then
        DelayCallMgr.CancelDelayCall(linkingInfo.hideDelay)
        linkingInfo.hideDelay = nil
    end

    linkingInfo.node:Start(
        fromTroopEntity:GetData().isSoldierTroop and fromTroopEntity:GetDisplay() or fromTroopEntity:GetDisplay():GetHero(),
        self.fromHeight or BattleConfig.Troop.TROOP_HEIGHT / 2,
        self.toTroopEntity:GetData().isSoldierTroop and self.toTroopEntity:GetDisplay() or self.toTroopEntity:GetDisplay():GetHero(),
        self.toHeight or BattleConfig.Troop.TROOP_HEIGHT / 2,
        duration, onShowed)

    if autoHide then
        linkingInfo.hideDelay = DelayCallMgr.DelayCall(function()
            self:HideLinking_(fromTroopEntity, autoHideDuration, false)
        end, duration + 0.1)
    end
end

function BCLinkingPlayer:HideLinking_(fromTroopEntity, duration, blockStartedEvent, callback)
    local linkingInfo = self.linkings[fromTroopEntity]
    if nil ~= linkingInfo then
        self.linkings[fromTroopEntity] = nil
        
        if nil ~= linkingInfo.hideDelay then
            DelayCallMgr.CancelDelayCall(linkingInfo.hideDelay)
            linkingInfo.hideDelay = nil
        end

        fromTroopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_DIE, linkingInfo.dieListener)
        linkingInfo.dieListener = nil

        linkingInfo.node:Over(duration, blockStartedEvent, true, callback)
    end
end

function BCLinkingPlayer:Play_(showStart)
    if false ~= showStart then
        if self.toTroopEntity and not self.toTroopEntity.dead then
            self:ShowLinking_(self.troopEntity, 0.1, true, 0.5)
        end
    end

    BattleCls.CBuffCmdAbstractPlayer.Play_(self)
end

function BCLinkingPlayer:PlayLinking(onLinking, fromTroopEntity)
    if nil == fromTroopEntity then
        fromTroopEntity = self.troopEntity
    end

    self:ShowLinking_(fromTroopEntity, 0.1, true, 0.4, onLinking)
end

function BCLinkingPlayer:Dispose()
    self:HideAllLinkings_(0, true)
    self.linkings = nil

    self.toTroopEntity = nil
    self.onToTroopDie = nil

    self.fromHeight = nil
    self.toHeight = nil

    BattleCls.CBuffCmdAbstractPlayer.Dispose(self)
end

function BCLinkingPlayer:HideAllLinkings_(duration, blockStartedEvent)
    for fromTroopEntity, linking in pairs(table.copy(self.linkings)) do
        self:HideLinking_(fromTroopEntity, duration, blockStartedEvent)
    end
    self.linkings = {}
end

return BCLinkingPlayer