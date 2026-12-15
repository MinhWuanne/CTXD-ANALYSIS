if     ProductLine.UseNation == "TaiWang" then
    require "src.app.common.config.data.HK.ConfigData.lua"
elseif ProductLine.UseNation == "Korea" then
    require "src.app.common.config.data.KOR.ConfigData.lua"
elseif ProductLine.UseNation == "Vietnam" then
    require "src.app.common.config.data.VN.ConfigData.lua"
elseif ProductLine.UseNation == "Indonesia" then
    require "src.app.common.config.data.IDN.ConfigData.lua"
elseif ProductLine.UseNation == "Singapore" then
    require "src.app.common.config.data.XM.ConfigData.lua"
elseif ProductLine.UseNation == "Japan" then
    require "src.app.common.config.data.JP.ConfigData.lua"
elseif ProductLine.UseNation == "America" then
    require "src.app.common.config.data.EN.ConfigData.lua"
else
    require "src.app.common.config.data.CN.ConfigData.lua"
end