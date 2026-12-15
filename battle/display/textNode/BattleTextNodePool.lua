BattleTextNodePool = BattleTextNodePool or {}

function BattleTextNodePool.Start()
    BattleTextNodePool.pool = {}

    BattleTextNodePool.nodeShowing = {}
    BattleTextNodePool.nodeShowing[1] = {}
    BattleTextNodePool.nodeShowing[2] = {}
end

function BattleTextNodePool.End()
    for type, _ in pairs(BattleTextNodePool.pool) do
        for _, text in pairs(BattleTextNodePool.pool[type]) do
            text:Dispose()
        end
    end

    BattleTextNodePool.pool = nil
    BattleTextNodePool.nodeShowing = nil
end

function BattleTextNodePool.IsStarted()
    return nil ~= BattleTextNodePool.pool
end

function BattleTextNodePool.PreCreateTextNode(textType, num)
    if nil == BattleTextNodePool.pool[textType] then
        BattleTextNodePool.pool[textType] = {}
    end
    
    for i = 1, num or 10 do
        table.insert(BattleTextNodePool.pool[textType], BattleTextNodePool.CreateTextNode_(textType))
    end
end

function BattleTextNodePool.GetTextNode(textType)
    if nil == BattleTextNodePool.pool[textType] then
        BattleTextNodePool.pool[textType] = {}
    end

    if nil == next(BattleTextNodePool.pool[textType]) then
        return BattleTextNodePool.CreateTextNode_(textType)
    else
        return table.remove(BattleTextNodePool.pool[textType], 1)
    end
end

function BattleTextNodePool.RecycleTextNode(textNode)
    table.insert(BattleTextNodePool.pool[textNode["textType"]], textNode)
end

function BattleTextNodePool.CreateTextNode_(textType)
    local textNode = nil

    if BattleConstants.TextNodeType.LABEL == textType then
        textNode = BattleCls.CTextNodeLabel.new()
        textNode:Init()
    elseif BattleConstants.TextNodeType.HURT == textType then
        textNode = BattleCls.CTextNodeHurt.new()
        textNode:Init()
    elseif BattleConstants.TextNodeType.HURT_CRITICAL == textType then
        textNode = BattleCls.CTextNodeHurtCritical.new()
        textNode:Init()
    elseif BattleConstants.TextNodeType.HURT_EXTRA_DAMAGE == textType then
        textNode = BattleCls.CTextNodeHurtExtraDamage.new()
        textNode:Init()
    elseif BattleConstants.TextNodeType.ABSORB == textType then
        textNode = BattleCls.CTextNodeAbsorb.new()
        textNode:Init()
    elseif BattleConstants.TextNodeType.REDUCE_DAMAGE == textType then
        textNode = BattleCls.CTextNodeReduceDamage.new()
        textNode:Init()
    elseif BattleConstants.TextNodeType.RECOVER == textType then
        textNode = BattleCls.CTextNodeRecover.new()
        textNode:Init()        
    elseif BattleConstants.TextNodeType.DODGE == textType then
        textNode = BattleCls.CTextNode.new()
        textNode:Init("battle_text_dodge")
    elseif BattleConstants.TextNodeType.EVADE == textType then
        textNode = BattleCls.CTextNode.new()
        textNode:Init("battle_text_evade")
    elseif BattleConstants.TextNodeType.MISS == textType then
        textNode = BattleCls.CTextNode.new()
        textNode:Init("battle_text_miss")
    elseif BattleConstants.TextNodeType.BUFF_ATTR == textType then
        textNode = BattleCls.CTextNodeBuffAttr.new()
        textNode:Init()
    elseif BattleConstants.TextNodeType.BUFF_STATUS == textType then
        textNode = BattleCls.CTextNodeBuffStatus.new()
        textNode:Init() 
    elseif BattleConstants.TextNodeType.SKILL_NAME == textType then
        textNode = BattleCls.CTextNodeSkillName.new()
        textNode:Init()
    elseif BattleConstants.TextNodeType.SKILL_NAME_WITH_PIC == textType then
        textNode = BattleCls.CTextNodeSkillNameWithPic.new()
        textNode:Init()
    elseif BattleConstants.TextNodeType.ULTIMATE_SKILL_CASTING_INTERRUPTED == textType then
        textNode = BattleCls.CTextNode.new()
        textNode:Init("battle_text_ultimate_skill_casting_inperrupted")
    elseif BattleConstants.TextNodeType.KILLING_SP == textType then
        textNode = BattleCls.CTextNodeKillingSP.new()
        textNode:Init()
    elseif BattleConstants.TextNodeType.EXECUTED == textType then
        textNode = BattleCls.CTextNodeExecuted.new()
        textNode:Init()
    elseif BattleConstants.TextNodeType.FORCE_ATTACK == textType then
        textNode = BattleCls.CTextNode.new()
        textNode:Init("battle_text_force_attack")
    elseif BattleConstants.TextNodeType.GEM_DAMAGE == textType then
        textNode = BattleCls.CTextNode.new()
        textNode:Init("battle_text_gemDamage")
    elseif BattleConstants.TextNodeType.COMBO == textType then
        textNode = BattleCls.CTextNodeCombo.new()
        textNode:Init()
    end

    assert(nil ~= textNode)

    textNode["textType"] = textType

    return textNode
end