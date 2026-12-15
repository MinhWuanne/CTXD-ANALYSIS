local BuffCmd = class("BuffCmd")

function BuffCmd:Init(buff, status, attr, linkParams)
    self.buff = buff
    self.player = nil

    if nil ~= status then
        self.type = BattleConstants.BuffCmdType.STATUS
        
        local i, j, level = string.find(status, BattleConstants.BuffCmdStatusType.SHIELDER_METAL .. ",(%d+)")
        if nil ~= i then
            self.status = BattleConstants.BuffCmdStatusType.SHIELDER_METAL
            self.level = tonumber(level)
            return
        end

        local i, j, level = string.find(status, BattleConstants.BuffCmdStatusType.SHIELDER_WHITE_TIGER .. ",(%d+)")
        if nil ~= i then
            self.status = BattleConstants.BuffCmdStatusType.SHIELDER_WHITE_TIGER
            self.level = tonumber(level)
            return
        end

        local i, j, level = string.find(status, BattleConstants.BuffCmdStatusType.SHIELDER_FALCHION .. ",(%d+)")
        if nil ~= i then
            self.status = BattleConstants.BuffCmdStatusType.SHIELDER_FALCHION
            self.level = tonumber(level)
            return
        end

        local i, j, level = string.find(status, BattleConstants.BuffCmdStatusType.SHIELDER_MAGIC .. ",(%d+)")
        if nil ~= i then
            self.status = BattleConstants.BuffCmdStatusType.SHIELDER_MAGIC
            self.level = tonumber(level)
            self.broken = false
            return
        end

        local i, j, sp = string.find(status, BattleConstants.BuffCmdStatusType.SEAL .. ",(%d+)")
        if nil ~= i then
            self.status = BattleConstants.BuffCmdStatusType.SEAL
            self.sp = tonumber(sp)
            self.spMax = BattleConstants.SP_SEAL_MAX
            self.sealBroken = false
            return
        end

        local i, j, level = string.find(status, BattleConstants.BuffCmdStatusType.EVOLVATION .. ",(%d+)")
        if nil ~= i then
            self.status = BattleConstants.BuffCmdStatusType.EVOLVATION
            self.level = tonumber(level)
            return
        end

        local i, j = string.find(status, BattleConstants.BuffCmdStatusType.MARK)
        if nil ~= i then
            self.status = BattleConstants.BuffCmdStatusType.MARK
            return
        end

        self.status = status

        if BattleConstants.BuffCmdStatusType.SHIELDER_FIRE == self.status then
            self.broken = false
        end

        if  BattleConstants.BuffCmdStatusType.SWORD_MALE == self.status or
            BattleConstants.BuffCmdStatusType.SWORD_FEMALE == self.status
        then
            self.swordBroken = false
        end
        
        return
    end

    if nil ~= attr then
        self.type = BattleConstants.BuffCmdType.ATTR

        local subStrs = string.split(attr, ",")
        if "stl" == subStrs[1] then
            self.stolen = true
            self.stolenParams = {}
            table.remove(subStrs, 1)
            table.insert(self.stolenParams, table.remove(subStrs, 1))
            table.insert(self.stolenParams, table.remove(subStrs, 1))
            table.insert(self.stolenParams, table.remove(subStrs, 1))
        else
            self.stolen = false
        end

        if tonumber(subStrs[3]) > 0 then
            self.attr = subStrs[1] .. "Incr"
        else
            self.attr = subStrs[1] .. "Decr"
        end

        self.attrName = subStrs[1]
        self.attrValue = subStrs[3] -- string

        if "0" == subStrs[2] then
            self.attrValue = tostring(tonumber(self.attrValue) / 100) .. "%"
        end

        return
    end
    
    if nil ~= linkParams then
        self.type = BattleConstants.BuffCmdType.LINKING

        self.linking = linkParams.linking
        self.to = linkParams.to

        return
    end
end

----------------------------------------------------------

function BuffCmd:ModifyByServer(buffCmd)
    if BattleConstants.BuffCmdType.STATUS == self.type then
        if BattleConstants.BuffCmdStatusType.EVOLVATION == self.status then
            self.level = buffCmd.level
            return true
        
        elseif BattleConstants.BuffCmdStatusType.SHIELDER_FALCHION == self.status then
            self.level = buffCmd.level
            return true
        end
    end

    return false
end

----------------------------------------------------------

function BuffCmd:AbsorbDamage(damage, damageType, firstOfMulti)
    if BattleConstants.BuffCmdType.STATUS == self.type then
        if BattleConstants.BuffCmdStatusType.SHIELDER_FIRE == self.status then
            return true

        elseif  BattleConstants.BuffCmdStatusType.SHIELDER_WATER == self.status and
                BattleConstants.DamageType.ULTIMATE == damageType
        then
            return true

        elseif  BattleConstants.BuffCmdStatusType.SHIELDER_EARTH == self.status and
                BattleConstants.DamageType.ULTIMATE ~= damageType
        then
            return true

        elseif  BattleConstants.BuffCmdStatusType.SHIELDER_METAL == self.status or
                BattleConstants.BuffCmdStatusType.SHIELDER_MAGIC == self.status
        then
            if firstOfMulti and self.level > 0 then
                self.level = self.level - 1
            end
            return true
        end
    end

    return false
end

function BuffCmd:ResistDamageForOther(firstOfMulti)
    if BattleConstants.BuffCmdType.STATUS == self.type then
        if BattleConstants.BuffCmdStatusType.SHIELDER_WHITE_TIGER == self.status then
            if firstOfMulti and self.level > 0 then
                self.level = self.level - 1
            end
            return true

        elseif BattleConstants.BuffCmdStatusType.SEAL == self.status then
            if firstOfMulti then
                self.sealBroken = true
            end
            return true
        
        elseif  BattleConstants.BuffCmdStatusType.SWORD_MALE == self.status or
                BattleConstants.BuffCmdStatusType.SWORD_FEMALE == self.status
        then
            if firstOfMulti then
                self.swordBroken = true
            end
            return true
        end
    end

    return false
end

function BuffCmd:Break()
    if BattleConstants.BuffCmdType.STATUS == self.type then
        if  BattleConstants.BuffCmdStatusType.SHIELDER_FIRE == self.status or
            BattleConstants.BuffCmdStatusType.SHIELDER_MAGIC == self.status
        then
            self.broken = true
            return true
        end
    end

    return false
end

function BuffCmd:ChangeSP(deltaSP)
    if BattleConstants.BuffCmdType.STATUS == self.type then
        if BattleConstants.BuffCmdStatusType.SEAL == self.status then
            self.sp = self.sp + deltaSP
            return true
        end
    end

    return false
end

return BuffCmd