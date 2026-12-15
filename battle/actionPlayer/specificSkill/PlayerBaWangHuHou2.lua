local PlayerBaWangHuHou2 = class("PlayerBaWangHuHou2", BattleCls.CPlayerCommonSkill)

function PlayerBaWangHuHou2:InitStepConditions_()
    BattleCls.CPlayerCommonSkill.InitStepConditions_(self)

    self.stepConditions["attack_stage_1_over"] = false
end

function PlayerBaWangHuHou2:OnInfoEvent_(eventName, params, callback)
    if "ATTACK_STAGE_1" == eventName then
        self:AttackStage1(function()
			self.stepConditions["attack_stage_1_over"] = true
			if nil ~= callback then callback() end
		end)

    elseif "ATTACK_STAGE_2" == eventName then
    	self:CheckAndRunFuncByConditions_(function()
    		self:AttackStage2(callback)
    	end, {"attack_stage_1_over"})

    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerBaWangHuHou2:AttackStage1(callback)
	local funcChain = FuncChainMgr.GetFuncChain()
    local funcs = {}

    for i = 1, self.skillInfo.multiHitTotal - 1 do
        table.insert(funcs, {function(callback)
            DelayCallMgr.DelayCall(function()
                self:RunSpecificHitForHitPlayersOfRunning_("hitted1", callback)
            end, i * 0.1)
        end})
    end

    table.insert(funcs, {BattleCls.CPlayerHaiXiaoFengJuan.CreateVortexes_, self})

    funcChain:PushFuncsCallbackLast(unpack(funcs))
    funcChain:Run(callback)
end

function PlayerBaWangHuHou2:AttackStage2(callback)
	self:RunSpecificHitForHitPlayersOfRunning_("hitted2", callback)
end

return PlayerBaWangHuHou2