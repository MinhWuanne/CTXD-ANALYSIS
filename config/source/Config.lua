require "src.app.common.config.ConfigData"

Config = Config or {}

Config.xml = ConfigData or {}

Config.tHERO_ID = {}

------------------------------

function Config.Init()
    Config.tHERO_ID = Config.GetDataWithId("hero", "id")
    Config.tCHAMP_ID = Config.GetDataWithId("hero", "champ_id")
end

function Config.GetData(key)
    return Config.xml[key]
end

-----------------
--@ key:  front表字段
--@ id：  以ID排序table
function Config.GetDataWithId(key, id)
    local _tData = Config.GetData(key)
    if not _tData[1][tostring(id)] then
        assert(false)
        return nil
    end
    local list = {}
    for _, v in ipairs(_tData) do
        list[v[tostring(id)]] = v
    end
    return list
end
