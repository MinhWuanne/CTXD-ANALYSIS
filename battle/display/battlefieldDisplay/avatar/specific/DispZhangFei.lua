local DispZhangFei = class("DispZhangFei", BattleCls.CDispHero)

function DispZhangFei:Init(owner, actionPath, actionFileName, idleActionEnabled)
    BattleCls.CDispHero.Init(self, owner, actionPath, actionFileName, idleActionEnabled)

    self.isTaunt = false
end

function DispZhangFei:Dispose()
    self.isTaunt = nil

    BattleCls.CDispHero.Dispose(self)
end

function DispZhangFei:SetDefaultScale(scale)
    self.defaultScale = cc.p(scale)
    self.avatarNode:SetScaleSandbox(self:GetScale_().x)
end

function DispZhangFei:GetDefaultScale()
    return self:GetScale_().x
end

function DispZhangFei:SetTaunt(isTaunt, animation, callback)
    self.isTaunt = isTaunt;

    local duration = animation and 0.5 or 0
    local zoom = wolf.DoScaleTo:Create(duration, self:GetScale_().x)

    self.avatarNode:RunAction(zoom, {BattleConstants.WolfActionType.SCALE}, callback)

    if self.isTaunt and animation then
        self:Dialog("battle_zhangfei_taunt")
    end
end

function DispZhangFei:GetScale_()
    return cc.pMul(self.defaultScale, self.isTaunt and 1.4 or 1)
end

return DispZhangFei