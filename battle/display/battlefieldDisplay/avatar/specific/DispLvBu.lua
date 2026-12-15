local DispLvBu = class("DispLvBu", BattleCls.CDispHero)

function DispLvBu:Init(owner, actionPath, actionFileName, idleActionEnabled)
    BattleCls.CDispHero.Init(self, owner, actionPath, actionFileName, idleActionEnabled)

    self.isCrazy = false
end

function DispLvBu:Dispose()
    self.isCrazy = nil

    BattleCls.CDispHero.Dispose(self)
end

function DispLvBu:SetDefaultScale(scale)
    self.defaultScale = cc.p(scale)
    self.avatarNode:SetScaleSandbox(self:GetScale_().x)
end

function DispLvBu:GetDefaultScale()
    return self:GetScale_().x
end

function DispLvBu:SetCrazy(isCrazy, animation, callback)
    self.isCrazy = isCrazy;

    local duration = animation and 0.5 or 0
    local zoom = wolf.DoScaleTo:Create(duration, self:GetScale_().x)

    self.avatarNode:RunAction(zoom, {BattleConstants.WolfActionType.SCALE}, callback)
end

function DispLvBu:GetScale_()
    return cc.pMul(self.defaultScale, self.isCrazy and 1.4 or 1)
end

return DispLvBu