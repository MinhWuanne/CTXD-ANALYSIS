--文件服务器
LoginFileServer = LoginFileServer or {}

if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
	LoginFileServer.host = "http://160.250.133.81:4001"
	LoginFileServer.port = nil
else
	LoginFileServer.host = "http://160.250.133.81:4001"
	LoginFileServer.port = nil
end


------------------ 国内 ----------------------
-- 99 testonline内部线上测试服
-- 01 渠道评测专用
-- 02 版署服
-- 10 阿里云测试服(2016.11.14)
-- 20 金山云测试服(2016.11.19)
-- 30 金山云QQ登录测试服(2016.12.1)
-- 40 金山云QQ登录测试服(2016.12.19)
-- 41 金山云留存测试(2017.1.7)
-- 50 付费删档测试(2017.2.27)
-- 52 应用宝删档测试(2017.4.12)
-- 53 删档安卓评测(2017.5.18)
-- 54 安卓硬核评测(2017.5.26)
-- 60 不删档测试(2017.4.12)
-- 70 安卓公测
-- 71 九游安卓公测
-- 72 应用宝安卓公测
-- 73 安卓投放服
-- 74 喜朴专服
-- 75 云娃专服
-- 76 游窝专服
-- 77 公会专服
-- 78 主公受惊服
------------------ 海外 -----------------------
-- 11 港台SixWaves服务器
-- 21 韩国eFun服务器
-- 31 日本SixWaves服务器
-- 41 越南服务器
-- 51 东南亚预留服务器
-----------------------------------------------

--服务端产品线
if     ConstantConfig.buildChannel == "701" 
	or ConstantConfig.buildChannel == "702" then -- 安卓公测
	LoginFileServer.product_id = 70
elseif ConstantConfig.buildChannel == "711" 
	or ConstantConfig.buildChannel == "712" then -- 九游安卓公测
	LoginFileServer.product_id = 71
elseif ConstantConfig.buildChannel == "721" then -- 应用宝安卓公测
	LoginFileServer.product_id = 72
elseif ConstantConfig.buildChannel == "731" then -- 安卓投放服
	LoginFileServer.product_id = 73
elseif ConstantConfig.buildChannel == "741" then -- 喜朴专服
	LoginFileServer.product_id = 74
elseif ConstantConfig.buildChannel == "751" then -- 云娃专服
	LoginFileServer.product_id = 75
elseif ConstantConfig.buildChannel == "761" then -- 游窝专服
	LoginFileServer.product_id = 76
elseif ConstantConfig.buildChannel == "771" then -- 公会专服
	LoginFileServer.product_id = 77
elseif ConstantConfig.buildChannel == "781" then -- 主公受惊服
	LoginFileServer.product_id = 78
elseif ConstantConfig.buildChannel == "791" then -- 穿行三国
	LoginFileServer.product_id = 79
elseif ConstantConfig.buildChannel == "111"
	or ConstantConfig.buildChannel == "112" 
	or ConstantConfig.buildChannel == "113" then -- 港台SixWaves服务器
	if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
		LoginFileServer.host = "https://192.168.1.111"
	else
		LoginFileServer.host = "http://192.168.1.111"
	end
	LoginFileServer.product_id = 11
elseif ConstantConfig.buildChannel == "211"
	or ConstantConfig.buildChannel == "212" 
	or ConstantConfig.buildChannel == "213"
	or ConstantConfig.buildChannel == "214" then -- 韩国eFun服务器
	if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
		LoginFileServer.host = "https://192.168.1.111"
	else
		LoginFileServer.host = "http://192.168.1.111"
	end
	LoginFileServer.product_id = 21
elseif ConstantConfig.buildChannel == "311"
	or ConstantConfig.buildChannel == "312" then -- 日本SixWaves服务器
	LoginFileServer.product_id = 31
	if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
		LoginFileServer.host = "https://192.168.1.111"
	else
		LoginFileServer.host = "http://192.168.1.111"
	end
	
elseif ConstantConfig.buildChannel == "411"
	or ConstantConfig.buildChannel == "412" then -- 越南服务器
	if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
		LoginFileServer.host = "https://192.168.1.111"
	else
		LoginFileServer.host = "http://192.168.1.111"
	end
	LoginFileServer.product_id = 41
elseif ConstantConfig.buildChannel == "511"
	or ConstantConfig.buildChannel == "512" then -- 印尼服务器
	if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
		LoginFileServer.host = "https://192.168.1.111"
	else
		LoginFileServer.host = "http://192.168.1.111"
	end
	LoginFileServer.product_id = 51
elseif ConstantConfig.buildChannel == "611"
	or ConstantConfig.buildChannel == "612" then -- 新马服务器
	if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
		LoginFileServer.host = "https://192.168.1.111"
	else
		LoginFileServer.host = "http://192.168.1.111"
	end
	LoginFileServer.product_id = 61
else
	if     SdkMgr.CallGetChannelId() == "22000120" 
		or SdkMgr.CallGetChannelId() == "22000125" then -- 游窝iOS专服
		LoginFileServer.product_id = 61
	elseif SdkMgr.CallGetChannelId() == "22000122" then -- 云娃专服
		LoginFileServer.product_id = 75
	else
		LoginFileServer.product_id = 60
	end
end