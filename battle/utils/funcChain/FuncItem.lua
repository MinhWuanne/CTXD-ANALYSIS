local FuncItem = class("FuncItem")

function FuncItem:Init(func, ...)
    self.func = func
    self.args = {...}
end

function FuncItem:Dispose()
    self.func = nil
    self.args = nil
end

function FuncItem:Call(callback)
    if nil == next(self.args) then
        self.func(callback)
    else
        table.insert(self.args, callback)
        self.func(unpack(self.args))
    end

    self.func = nil
    self.args = nil
end

return FuncItem