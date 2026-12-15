FunctionNewMgr = tableEx("FunctionNewMgr",FunctionNewMgr)

FunctionNewMgr.function_new_data = {}
FunctionNewMgr.function_new_state = false --默认关闭

FunctionNewMgr.ui_root = nil

FunctionNewMgr.gm_state = true --gm默认开启
--功能解锁完毕回调
FunctionNewMgr.complete = nil

function FunctionNewMgr.Init()

end

function FunctionNewMgr.Free()

end

function FunctionNewMgr.Start()
    FunctionNewMgr.ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/function_new.layout")

    FunctionNewMgr.ShowFunctionNew()
end

function FunctionNewMgr.ShowFunctionNew()
    wolf.UnitUIMgr:GetInstance():ToTop(FunctionNewMgr.ui_root)
    
    local functionNew = require("src.app.upgrade.FunctionNew").new()
    
    functionNew:Start(FunctionNewMgr.GetFunctionNewData())
    FunctionNewMgr.function_new_data = {}
end

function FunctionNewMgr.GetFunctionNewData()
    local function GetFuncData(func, id)
        if nil == func then
            return
        end
        for _, v in ipairs(func) do
            if tonumber(id) == tonumber(v.func_id) then
                return tonumber(v.show)
            end
        end
    end
    
    local func = Config.GetData("func")
    
    local functionNew = {}
    for _, data in ipairs(FunctionNewMgr.function_new_data) do
        if GetFuncData(func, data.itemId) == 0 then --开启
            table.insert(functionNew, data)
        end
    end

    return functionNew
end

function FunctionNewMgr.Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/function_new.layout")
end

--新功能开启推送
function FunctionNewMgr.FunctionNew(data)
    --把所有的数据都接受一下 服务器的数据是一条一条推送过来的
    table.insert(FunctionNewMgr.function_new_data, data)
    FunctionNewMgr.CheckFunctionNew()
end

--开启关闭状态
function FunctionNewMgr.SetLevelUpState(state,callback)
    FunctionNewMgr.function_new_state = state
    if not FunctionNewMgr.CheckFunctionNew() then
        --if callback then callback() end
    else
        FunctionNewMgr.complete = callback
    end
end

--主动show出开启界面
function FunctionNewMgr.CheckFunctionNew()
    if true == FunctionNewMgr.CanShowView() then
        PageMgr.OpenMgr("FunctionNewMgr")
        return true
    end
    return false
end

--判断是否可以显示，依赖于所在的模块 以及升级的数据是否存在 功能开启的数据是否存在
function FunctionNewMgr.CanShowView()
    --for gm
    if false == FunctionNewMgr.gm_state then return false end
    
    if true == FunctionNewMgr.function_new_state and false == UpgradeMgr.IsPlayerLvUpShow() 
        and 0 ~= #FunctionNewMgr.function_new_data and 0 ~= #(FunctionNewMgr.GetFunctionNewData()) then
        return true
    end
    return false
end

