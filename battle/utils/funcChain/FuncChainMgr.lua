FuncChainMgr = FuncChainMgr or {}

function FuncChainMgr.Start()
    if FuncChainMgr.isStarted then return end

    FuncChainMgr.funcChainPool = {}
    FuncChainMgr.funcItemPool = {}

    FuncChainMgr.isStarted = true
end

function FuncChainMgr.End()
    if not FuncChainMgr.isStarted then return end

    FuncChainMgr.funcChainPool = nil
    FuncChainMgr.funcItemPool = nil

    FuncChainMgr.isStarted = false
end

function FuncChainMgr.IsStarted()
    return FuncChainMgr.isStarted
end

function FuncChainMgr.GetFuncChain()
    local funcChain
    if next(FuncChainMgr.funcChainPool) then
        funcChain = table.remove(FuncChainMgr.funcChainPool, 1)
    else
        funcChain = (require "src.app.battle.utils.funcChain.FuncChain").new()
    end

    funcChain:Init()

    return funcChain
end

function FuncChainMgr.RecycleFuncChain(funcChain)
    funcChain:Dispose()

    table.insert(FuncChainMgr.funcChainPool, funcChain)
end

function FuncChainMgr.GetFuncItem(func, ...)
    local funcItem
    if #FuncChainMgr.funcItemPool <= 0 then
        funcItem = (require "src.app.battle.utils.funcChain.FuncItem").new()
    else
        funcItem = table.remove(FuncChainMgr.funcItemPool, 1)
    end

    funcItem:Init(func, ...)

    return funcItem
end

function FuncChainMgr.RecycleFuncItem(funcItem)
    funcItem:Dispose()

    table.insert(FuncChainMgr.funcItemPool, funcItem)
end