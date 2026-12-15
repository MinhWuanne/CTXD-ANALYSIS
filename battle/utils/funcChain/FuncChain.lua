local FuncChain = class("FuncChain")

function FuncChain:Init()
    self.items = {}
end

function FuncChain:Dispose()
    for _, item in pairs(self.items) do
        FuncChainMgr.RecycleFuncItem(item)
    end
    self.items = nil
end

function FuncChain:PushFunc(func, ...)
    local funcItem = FuncChainMgr.GetFuncItem(func, ...)
    table.insert(self.items, funcItem)
end

function FuncChain:PushFuncsCallbackFixed(...)
    local funcItems = self:PushFuncs_(...)
    funcItems.way = "fixed"
end

function FuncChain:PushFuncsCallbackLast(...)
    local funcItems = self:PushFuncs_(...)
    funcItems.way = "last"
end

function FuncChain:PushFuncsCallbackFirst(...)
    local funcItems = self:PushFuncs_(...)
    funcItems.way = "first"
end

function FuncChain:PushDelay(delay)
    table.insert(self.items, delay)
end

function FuncChain:Cancel()
    for _, item in pairs(self.items) do
        FuncChainMgr.RecycleFuncItem(item)
    end
    self.items = {}
end

function FuncChain:PushFuncs_(...)
    local funcsWithArgs = {...}
    local funcItems = {}
    funcItems.funcs = {}
    local func
    local funcItem
    for _, funcWithArgs in pairs(funcsWithArgs) do
        func = table.remove(funcWithArgs, 1)
        funcItem = FuncChainMgr.GetFuncItem(func, unpack(funcWithArgs))
        table.insert(funcItems.funcs, funcItem)
    end

    table.insert(self.items, funcItems)

    return funcItems
end

function FuncChain:Run(callback, ...)
    local args = {...}

    local function RunNextFunc()
        if nil ~= next(self.items) then
            local item = self.items[1]
            table.remove(self.items, 1)

            if iskindof(item, "FuncItem") then
                item:Call(RunNextFunc)
                FuncChainMgr.RecycleFuncItem(item)

            elseif "table" == type(item) then
                if nil == next(item.funcs) then
                    RunNextFunc()
                elseif "fixed" == item.way then
                    for i = 1, #item.funcs do
                        if i ~= #item.funcs then
                            item.funcs[i]:Call(nil)
                        else
                            item.funcs[i]:Call(RunNextFunc)
                        end
                        FuncChainMgr.RecycleFuncItem(item.funcs[i])
                    end
                elseif "first" == item.way then
                    local finishedNum = 0
                    local function OnOneFinished()
                        finishedNum = finishedNum + 1
                        if finishedNum == 1 then
                            RunNextFunc()
                        end
                    end
                    for i = 1, #item.funcs do-- frist 为什么要用for循环单独调用一个就行
                        item.funcs[i]:Call(OnOneFinished)
                        FuncChainMgr.RecycleFuncItem(item.funcs[i])
                    end
                elseif "last" == item.way then
                    local finishedNum = 0
                    local function OnOneFinished()
                        finishedNum = finishedNum + 1
                        if finishedNum == #item.funcs then
                            RunNextFunc()
                        end
                    end
                    for i = 1, #item.funcs do
                        item.funcs[i]:Call(OnOneFinished)
                        FuncChainMgr.RecycleFuncItem(item.funcs[i])
                    end
                end
            elseif "number" == type(item) then
                DelayCallMgr.DelayCall(RunNextFunc, item)
            end
        
        else
            if nil ~= callback then callback(unpack(args)) end

            FuncChainMgr.RecycleFuncChain(self)
        end
    end

    RunNextFunc()
end

return FuncChain