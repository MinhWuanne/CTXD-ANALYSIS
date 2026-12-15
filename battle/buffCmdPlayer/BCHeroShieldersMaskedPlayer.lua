local BCHeroShieldersMaskedPlayer = class("BCHeroShieldersMaskedPlayer", BattleCls.CBCStatusPlayer)

function BCHeroShieldersMaskedPlayer:Play_(showText)
    assert(not self.played)

    self.hero = self.troopEntity:GetDisplay():GetHero()

    local mask = wolf.UnitUIMgr:CreateUITemplate("battle_rotating_front_mask")
    mask.rulesClip = wolf.UnitUIMgr:GetUINode(mask, "RulesClip")
    local node = self:CreateShielderNode_()
    mask.rulesClip:AddChild(node)
    node:SetLocalPos(cc.p(mask.rulesClip:GetSize().x / 2, mask.rulesClip:GetSize().y))

    self.maskFront = BattleCls.CBattlefieldDisplay.new()
    self.maskFront:Init(mask)

    self.hero:AddBoundEffectToUpper(self.maskFront, false)
    self.maskFront:SetHeight(self.buffEffectsInfo.shielder.height or 0)
    self.maskFront:SetUpdateTimerKeeping(self.buffEffectsInfo.shielder.keepUpdateTimer or true)

    local mask = wolf.UnitUIMgr:CreateUITemplate("battle_rotating_back_mask")
    mask.rulesClip = wolf.UnitUIMgr:GetUINode(mask, "RulesClip")
    local node = self:CreateShielderNode_()
    mask.rulesClip:AddChild(node)
    node:SetLocalPos(cc.p(mask.rulesClip:GetSize().x / 2, 0))

    self.maskBack = BattleCls.CBattlefieldDisplay.new()
    self.maskBack:Init(mask)

    self.hero:AddBoundEffectToLower(self.maskBack, false)
    self.maskBack:SetHeight(self.buffEffectsInfo.shielder.height or 0)
    self.maskBack:SetUpdateTimerKeeping(self.buffEffectsInfo.shielder.keepUpdateTimer or true)

    BattleCls.CBCStatusPlayer.Play_(self, showText)
end

function BCHeroShieldersMaskedPlayer:Dispose()
    if self.played then
        self:DestroyShielderNode_(self.maskFront:GetNodeBattlefield().rulesClip:GetChildAt(0))
        self.hero:RemoveBoundEffectFromUpper(self.maskFront, true)
        self.maskFront = nil

        self:DestroyShielderNode_(self.maskBack:GetNodeBattlefield().rulesClip:GetChildAt(0))
        self.hero:RemoveBoundEffectFromLower(self.maskBack, true)
        self.maskBack = nil

        self.hero = nil
    end

    BattleCls.CBCStatusPlayer.Dispose(self)
end

function BCHeroShieldersMaskedPlayer:CreateShielderNode_()
    local FILE = self.buffEffectsInfo.shielder.file
    local node = BattleMgrCur.GetWolfNodePool():GetNode(BattleConstants.NodeType.DRAGON_BONES)
    node:SetFileInfo(FILE)
    node:SetDragonBones(self.buffEffectsInfo.shielder.res)
    local scale = 1 / (ResScaleTable[FILE] or 1)
    scale = cc.p(scale, scale)
    if nil ~= self.buffEffectsInfo.shielder.scale then
        if "number" == type(self.buffEffectsInfo.shielder.scale) then
            scale = cc.pMul(scale, self.buffEffectsInfo.shielder.scale)
        elseif "table" == type(self.buffEffectsInfo.shielder.scale) and self.buffEffectsInfo.shielder.scale.x and self.buffEffectsInfo.shielder.scale.y then
            scale.x = scale.x * self.buffEffectsInfo.shielder.scale.x
            scale.y = scale.y * self.buffEffectsInfo.shielder.scale.y
        end
    end
    node:SetLocalScale(scale)

    node:Play()

    return node
end

function BCHeroShieldersMaskedPlayer:DestroyShielderNode_(node)
    node:LeaveParent()
    BattleMgrCur.GetWolfNodePool():RecycleNode(node, BattleConstants.NodeType.DRAGON_BONES)
end

function BCHeroShieldersMaskedPlayer:FadeOut_(duration, callback)
    self.maskFront:FadeOut(duration)
    self.maskBack:FadeOut(duration)

    BattleCls.CBCStatusPlayer.FadeOut_(self, duration, callback)
end

return BCHeroShieldersMaskedPlayer