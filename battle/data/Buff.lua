local Buff = class("Buff")

function Buff:Init(data)
    self.id = data["buffId"]
    self.uId = data["uId"]

    self.roundTotal = data["round"]
    self.roundCurrent = data["curRound"]

    self.buffCmds = {}
    self:InitBuffCmds_(data)

    self.ownerLoc = BattleConstants.TROOP_LOC_NONE
end

function Buff:InitBuffCmds_(data)
    local buffCmd = nil

    if nil ~= data["status"] and "" ~= data["status"] then
        for _, status in pairs(string.split(data["status"], ";")) do
            buffCmd = BattleCls.CBuffCmd.new()
            buffCmd:Init(self, status, nil, nil)
            table.insert(self.buffCmds, buffCmd)
        end
    end

    if nil ~= data["attr"] and "" ~= data["attr"] then
        for _, attr in pairs(string.split(data["attr"], ";")) do
            buffCmd = BattleCls.CBuffCmd.new()
            buffCmd:Init(self, nil, attr, nil)
            table.insert(self.buffCmds, buffCmd)
        end
    end
    
    if nil ~= data["linkIds"] then
        for _, linkTarget in pairs(data["linkIds"]) do
            buffCmd = BattleCls.CBuffCmd.new()
            buffCmd:Init(self, nil, nil, {
                linking = data["linkType"],
                to = BattleConfig.ConverMiniLoc2Loc(linkTarget)})
            table.insert(self.buffCmds, buffCmd)
        end
    end
end

function Buff:ModifyByServer(buff)
    local buffCmdsModified = {}

    for _, buffCmd in pairs(buff.buffCmds) do
        for _, buffCmdOriginal in pairs(self.buffCmds) do
            if false == table.indexof(buffCmdsModified, buffCmdOriginal) then
                if  (BattleConstants.BuffCmdType.STATUS == buffCmdOriginal.type and buffCmd.status == buffCmdOriginal.status) or
                    (BattleConstants.BuffCmdType.ATTR == buffCmdOriginal.type and buffCmd.attr == buffCmdOriginal.attr) or
                    (BattleConstants.BuffCmdType.LINKING == buffCmdOriginal.type and buffCmd.linking == buffCmdOriginal.linking and buffCmd.to == buffCmdOriginal.to)
                then
                    buffCmdOriginal:ModifyByServer(buffCmd)
                    table.insert(buffCmdsModified, buffCmdOriginal)
                    break
                end
            end
        end
    end

    return buffCmdsModified
end

function Buff:AddRound()
    self.roundCurrent = self.roundCurrent + 1
end

return Buff