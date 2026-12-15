local ActHurt = class("ActHurt", BattleCls.CActBase)

function ActHurt:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.HURT

    self.damage = data["hp"]
    self.crit = data["crit"]
    self.extraDamage = data["extraHp"]
    self.reduceDamage = data["reduceHp"]
    
    self.specialEffects = {}
    if data["equipEffect"] then
        for _, effectType in pairs(data["equipEffect"]) do
            table.insert(self.specialEffects, effectType)
        end
    end
end

function ActHurt:GenerateMulitDamage(multiHitTotal, multiHitCritAt)
    local damages = {}
    local extraDamages = {}
    local reduceDamages = {}

    ------------------------------------------------------------

    if 1 == multiHitTotal then
        if self.damage > 0 then
            damages[1] = self.damage
            extraDamages[1] = self.extraDamage
        end
        if self.reduceDamage > 0 then
            reduceDamages[1] = self.reduceDamage
        end
        if self.damage > 0 and self.reduceDamage > 0 and 1 == multiHitCritAt then
            multiHitCritAt = 2
        end
    
    else
        local reduceDamageTimes = math.floor(self.reduceDamage / (self.damage + self.reduceDamage) * multiHitTotal)
        if self.reduceDamage > 0 and 0 == reduceDamageTimes then
            reduceDamageTimes = 1
        end
        local damageTimes = multiHitTotal - reduceDamageTimes

        local offset

        if reduceDamageTimes > 0 then 
            local avgReduceDamage = math.round(self.reduceDamage / reduceDamageTimes)
            for i = 1, reduceDamageTimes - 1 do
                offset = math.round(avgReduceDamage * math.random() * (2 / reduceDamageTimes) - avgReduceDamage / reduceDamageTimes)
                reduceDamages[i] = avgReduceDamage + offset
            end
            reduceDamages[reduceDamageTimes] = self.reduceDamage
            for i = 1, reduceDamageTimes - 1 do
                reduceDamages[reduceDamageTimes] = reduceDamages[reduceDamageTimes] - reduceDamages[i]
            end
        end

        if damageTimes > 0 then
            local avgDamage = math.round(self.damage / damageTimes)
            for i = 1, damageTimes - 1 do
                offset = math.round(avgDamage * math.random() * (2 / damageTimes) - avgDamage / damageTimes)
                damages[i] = avgDamage + offset
            end
            damages[damageTimes] = self.damage
            for i = 1, damageTimes - 1 do
                damages[damageTimes] = damages[damageTimes] - damages[i]
            end

            if nil ~= multiHitCritAt and multiHitCritAt > reduceDamageTimes then
                local maxHurtIdx = 0
                local maxHurt = 0
                for i = 1, #damages do
                    if damages[i] > maxHurt then
                        maxHurtIdx = i
                        maxHurt = damages[i]
                    end
                end
                table.remove(damages, maxHurtIdx)
                table.insert(damages, multiHitCritAt - reduceDamageTimes, maxHurt)
            end

            for _, damage in pairs(damages) do
                table.insert(extraDamages, math.round(damage / self.damage * self.extraDamage))
            end
        end
    end

    return damages, extraDamages, reduceDamages
end

return ActHurt