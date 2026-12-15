local DispAvatarProxy = class("DispAvatarProxy")

function DispAvatarProxy:SetAvatar(avatar)
    self.avatar = avatar
end

function DispAvatarProxy:PlayIdle(...)
    return false
end

function DispAvatarProxy:PlayMove(...)
    return false
end

function DispAvatarProxy:PlayCloseAttack(...)
    return false
end

function DispAvatarProxy:PlayShoot(...)
    return false
end

function DispAvatarProxy:PlayDie(...)
    return false
end

function DispAvatarProxy:PlayRevive(...)
    return false
end

function DispAvatarProxy:PlayHitted(...)
    return false
end

return DispAvatarProxy