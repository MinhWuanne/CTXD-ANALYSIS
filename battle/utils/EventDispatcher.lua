local EventDispatcher = class("EventDispatcher")

function EventDispatcher:Init(owner)
    self.owner = owner
    self.listeners = {}
end

function EventDispatcher:Dispose()
    self.owner = nil
    self.listeners = {}
end

function EventDispatcher:AddEventListener(eventType, func)
    if nil == self.listeners[eventType] then
        self.listeners[eventType] = {}
    end

    if false == table.indexof(self.listeners[eventType], func) then
        table.insert(self.listeners[eventType], func)
    end
end

function EventDispatcher:RemoveEventListener(eventType, func)
    if nil == func then
        self.listeners[eventType] = nil
    elseif nil ~= self.listeners[eventType] then
        table.removebyvalue(self.listeners[eventType], func)
    end
end

function EventDispatcher:Dispatch(eventType, ...)
    if nil ~= self.listeners[eventType] then
        for _, func in pairs(table.copy(self.listeners[eventType])) do
            func(self.owner, unpack{...})
        end
    end
end

return EventDispatcher