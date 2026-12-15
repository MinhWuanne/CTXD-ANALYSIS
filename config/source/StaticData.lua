StaticData = StaticData or {}

local pre_path = "Data/Game/Config/"

function StaticData.GetStaticData(file)
    if not StaticData.xml then
        StaticData.xml = {}
    end
    --
    if not StaticData.xml[file] then
        StaticData.xml[file] = StaticData._ConfigXML(file)
    end
    return StaticData.xml[file]
end

function StaticData._ConfigXML(file)
    assert(file, "xml file not nil")
    local path = pre_path .. file .. ".xml"
    local xml = require("src.wolf.utility.xmlParser").new()
    --
    local _tXml = {}
    local obj = xml:loadFile(path)
    local index = 1
    for _, tbl_data in pairs(obj.info.item) do
        local _data = {}
        local _tPro = tbl_data:properties()
        for k, v in pairs(_tPro) do
            _data[v.name] = tbl_data:getProperty(v.name)
        end
        table.insert(_tXml, _data)
    end
    return _tXml
end
