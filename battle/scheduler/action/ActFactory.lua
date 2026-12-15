ActFactory = ActFactory or {}

function ActFactory.CreateAct(data, roundIdx, parentAct)
    local act = nil

    if "SKILL" == data["type"] then
        act = BattleCls.CActSkill.new()
    elseif "SP" == data["type"] then
        act = BattleCls.CActSP.new()
    elseif "HURT" == data["type"] then
        if data["hp"] >= 0 then
            act = BattleCls.CActHurt.new()
        else
            act = BattleCls.CActRecover.new()
        end
    elseif "HITBACK" == data["type"] then
        act = BattleCls.CActHitBack.new()
    elseif "DODGE" == data["type"] then
        act = BattleCls.CActDodge.new()
    elseif  "EVADE" == data["type"] then
        act = BattleCls.CActEvade.new()
    elseif "GEM_DAMAGE" == data["type"] then
        act = BattleCls.CActGemDamage.new()
    elseif "MISS" == data["type"] then
        act = BattleCls.CActMiss.new()
    elseif "DIE" == data["type"] then
        act = BattleCls.CActDie.new()
    elseif "ADBUFF" == data["type"] then
        act = BattleCls.CActAddBuff.new()
    elseif "RMBUFF" == data["type"] then
        act = BattleCls.CActRemoveBuff.new()
    elseif "SOLO" == data["type"] then
        act = BattleCls.CActSolo.new()
    elseif "ULT_READY" == data["type"] then
        act = BattleCls.CActUltSkillReady.new()
    elseif "ULT_END" == data["type"] then
        act = BattleCls.CActUltSkillEnd.new()
    elseif "GUIDE" == data["type"] then
        act = BattleCls.CActGuide.new()
    elseif "STL" == data["type"] then
        act = BattleCls.CActStolen.new()
    elseif "LINKING" == data["type"] then
        act = BattleCls.CActLink.new()
    elseif "YXSP" == data["type"] then
        act = BattleCls.CActSPSeal.new()
    elseif "CP" == data["type"] then
        act = BattleCls.CActShiftLoc.new()
    elseif "BUFF_STATE_CHANGE" == data["type"] then
        act = BattleCls.CActModifyBuff.new()
    elseif "MAXHP_CHANGE" == data["type"] then
        act = BattleCls.CActModifyHPMax.new()
    elseif "BAGUA" == data["type"] then
        act = BattleCls.CActEightDiagrams.new()
    end

    assert(nil ~= act, data["type"])

    act:Init(data, roundIdx, parentAct)

    return act
end