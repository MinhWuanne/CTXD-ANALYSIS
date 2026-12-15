local State = class("State")

function State:Enter(owner)

end

function State:Update(owner, delta)

end

function State:Exit(owner)

end

function State:OnTelegram(owner, msg, ...)

end

return State