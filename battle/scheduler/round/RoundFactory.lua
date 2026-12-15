RoundFactory = RoundFactory or {}

function RoundFactory.CreateRound(data, idx)
    local round = nil
    if BattleConstants.RoundType.BATTLE_START == data["type"] then
        round = BattleCls.CRoundBattleStart.new()
    elseif BattleConstants.RoundType.BATTLE_RUNNING == data["type"] then
        round = BattleCls.CRoundBattleRunning.new()
    elseif BattleConstants.RoundType.BATTLE_NEXT == data["type"] then
        if BattleConstants.Side.BOTH == data["battleInfo"]["side"] then
            round = BattleCls.CRoundBattleStart.new()
        else
            round = BattleCls.CRoundBattleNext.new()
        end
    elseif BattleConstants.RoundType.SECTION_START == data["type"] then
        round = BattleCls.CRoundSectionStart.new()
    elseif BattleConstants.RoundType.SECTION_NEXT == data["type"] then
        round = BattleCls.CRoundSectionNext.new()
    elseif BattleConstants.RoundType.BATTLE_END == data["type"] then
        round = BattleCls.CRoundBattleEnd.new()
    elseif BattleConstants.RoundType.OCCUPY_CD == data["type"] then
        round = BattleCls.CRoundOccupyCD.new()
    elseif BattleConstants.RoundType.MAX_ROUND == data["type"] then
        round = BattleCls.CRoundMaxRound.new()
    end

    if nil ~= round then
        round:Init(data, idx)
    end

    return round
end