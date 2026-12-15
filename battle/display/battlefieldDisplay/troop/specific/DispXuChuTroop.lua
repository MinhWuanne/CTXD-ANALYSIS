local DispXuChuTroop = class("DispXuChuTroop", BattleCls.CDispCloseTroop, BattleCls.CDispEvolvableTroopExtend)

function DispXuChuTroop:Init(owner, heroActionPath, soldierActionPath)
    BattleCls.CDispCloseTroop.Init(self, owner, heroActionPath, soldierActionPath)
    BattleCls.CDispEvolvableTroopExtend.Init(self)

    self.onSoldierToReviveFunc = function(sender, soldier)
        if self.owner:GetEvolvation() >= 1 then
            soldier:Hide()
            soldier:SetActionFileName("invisible")
        end
    end
    self.owner:AddEventListener(BattleConstants.EventType.SOLDIER_TO_REVIVE, self.onSoldierToReviveFunc)
end

function DispXuChuTroop:Dispose()
    self.owner:RemoveEventListener(BattleConstants.EventType.SOLDIER_TO_REVIVE, self.onSoldierToReviveFunc)
    self.onSoldierToReviveFunc = nil

    BattleCls.CDispEvolvableTroopExtend.Dispose(self)
    BattleCls.CDispCloseTroop.Dispose(self)
end

function DispXuChuTroop:UpdateEvolvation(animation, callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    table.insert(funcs, {BattleCls.CDispEvolvableTroopExtend.UpdateEvolvation, self, animation})

    local formationChanged = false
    if self.owner:GetEvolvation() >= 1 and self.evolvationLevel < 1 then
        self.formation = table.deepCopy(self.formation)
        self.formation[1] = cc.p(0, 0)
        formationChanged = true
        
        for _, soldier in pairs(self.soldiers) do
            if animation then
                table.insert(funcs, {function(callback)
                    soldier:FadeOut(0.3, function()
                        soldier:SetActionFileName("invisible")
                        if nil ~= callback then callback() end
                    end)
                end})
            else
                soldier:Hide()
                soldier:SetActionFileName("invisible")
            end
        end
    
    elseif self.evolvationLevel >= 1 and self.owner:GetEvolvation() < 1 then
        self.formation = BattleConfig.GetTroopFormation(self.owner:GetData().type, self.owner:GetFormationType(), self:GetSide())
        formationChanged = true

        local actionFileName = self.owner:GetData().soldierPic
        for _, soldier in pairs(self.soldiers) do
            if animation then
                table.insert(funcs, {function(callback)
                    soldier:SetActionFileName(actionFileName)
                    soldier:FadeIn(0.3, callback)
                end})
            else
                soldier:SetActionFileName(actionFileName)
                soldier:Show()
            end
        end
    end

    if formationChanged then
        if BattleMgr.IStateIdle == self.hero.stateMachine:GetCurState() or BattleMgr.IStateMove == self.hero.stateMachine:GetCurState() then
            table.insert(funcs, {function(callback)
                local duration = animation and -1 or 0
                self.hero:PlayMove(self:GetAvatarPosInFormation(self.hero), duration, nil, nil, true, false, callback)
            end})
        end
    end

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function DispXuChuTroop:UpdateFormation(moveImmediately, callback)
    if self.evolvationLevel >= 1 then
        if nil ~= callback then callback() end
    else
        BattleCls.CDispCloseTroop.UpdateFormation(self, moveImmediately, callback)
    end
end

return DispXuChuTroop