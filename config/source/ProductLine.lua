ProductLine = ProductLine or {}

ProductLine.UseMainland         = true     --是否是大陆
ProductLine.UseHWYMN 			= false    --是否使用海外有猫腻sdk
ProductLine.UseSixWaves         = false    --港澳台sixwaves
ProductLine.UseJPSixWaves       = false    --日本sixwaves
ProductLine.UseSwMyCard         = false    --港澳台sixwaves -mycard
ProductLine.useEfun             = false    --efunSdk
ProductLine.efunAnroidTS        = false    --efun TStore
ProductLine.efunRPIN            = false    --efun 印尼
ProductLine.efunXM            	= false    --efun 新马
ProductLine.moFangSwitch 		= false    --魔方开关权限
ProductLine.useMobo             = false    --mobo
ProductLine.UseBT            	= false    --BT服

-- 游戏内功能标识
ProductLine.UseCostLimit        = true     --是否使用消费提示
ProductLine.UseTermsService     = nil      --是否提示服务条款
ProductLine.UseSilenceDownload  = false    --是否启用静默加载
ProductLine.UseNation           = nil      --国家
ProductLine.UseHarmoniousActress= nil      --是否适用女优和谐版
ProductLine.UseSpeechType       = nil      --1,讯飞语音;2,腾讯语音
ProductLine.UseSexGirl			= false    --是否使用暴露的女性武将
ProductLine.CheckAndriodPermission = false --是否在sdk初始化的时候检查安卓权限
ProductLine.enableSendMsg = true 		   --是否可以让玩家进行聊天(弹幕)发送.

if     ConstantConfig.buildChannel == "111"
	or ConstantConfig.buildChannel == "112"
	or ConstantConfig.buildChannel == "113" then -- 港台SixWaves服务器
	--
	ClientLocalData.UserInfo.language = "2"
	ProductLine.UseNation = "TaiWang"
	--
	ProductLine.UseMainland = false
	ProductLine.UseSixWaves = true
	if ConstantConfig.buildChannel == "113" then
		ProductLine.UseSwMyCard = true
	end
	--
	ProductLine.UseSexGirl = true
elseif ConstantConfig.buildChannel == "121" 
	or ConstantConfig.buildChannel == "122" then -- 港台自营

	ClientLocalData.UserInfo.language = "2"
	ProductLine.UseNation = "TaiWang"
	--
	ProductLine.UseMainland = false
	ProductLine.UseHWYMN 	= true
	--
	ProductLine.UseSexGirl = true

elseif ConstantConfig.buildChannel == "211" 
	or ConstantConfig.buildChannel == "212"
	or ConstantConfig.buildChannel == "213"
	or ConstantConfig.buildChannel == "214" then -- 韩国eFun服务器
	--
	ClientLocalData.UserInfo.language = "5"
	ProductLine.UseNation = "Korea"
	--
	ProductLine.useEfun 	= true
	ProductLine.UseMainland = false
	ProductLine.UseTermsService = false
	ProductLine.UseSpeechType   = 2
	ProductLine.CheckAndriodPermission = true
	--
	if     ConstantConfig.buildChannel == "212" then
		if tonumber(string.split(ConstantConfig.buildVersion, ".")[4]) < 46600 then
			ProductLine.UseSpeechType = nil
		end
	elseif ConstantConfig.buildChannel == "213" then
		ProductLine.efunAnroidTS = true
	end
	-- 在 InitScene:onEnter() 二次赋值
	ProductLine.UseHarmoniousActress = false
	--
	ProductLine.moFangSwitch = true
	ProductLine.UseSexGirl = false
	--
elseif ConstantConfig.buildChannel == "311"
	or ConstantConfig.buildChannel == "312" then -- 日本SixWaves服务器
	--
	ClientLocalData.UserInfo.language = "8"
	ProductLine.UseNation = "Japan"
	--
	ProductLine.UseMainland = false 
	ProductLine.UseTermsService = false
	ProductLine.UseJPSixWaves = true
	--
	ProductLine.UseSexGirl = true
elseif ConstantConfig.buildChannel == "411"
	or ConstantConfig.buildChannel == "412" then -- 越南服务器
	--
	ProductLine.CheckAndriodPermission = true
	ClientLocalData.UserInfo.language = "4"
	ProductLine.UseNation = "Vietnam"
	ProductLine.useMobo = true
	--
	ProductLine.UseMainland = false
	ProductLine.UseTermsService = false
	--
	ProductLine.UseSexGirl = false
elseif ConstantConfig.buildChannel == "511"
	or ConstantConfig.buildChannel == "512" then -- 印尼服务器
	--
	if ClientLocalData.UserInfo.language == "0" then
		-- 首次启动根据设备语言
		if SdkMgr.CallGetPhoneLanguage() == "id" then
			ClientLocalData.UserInfo.language = "6"
		else
			ClientLocalData.UserInfo.language = "7"
		end
	end
	-- 采用OBB形式，不再启动下载更新
	if cc.PLATFORM_OS_ANDROID == TargetPlatform then
		-- ConstantConfig.isMinPack = false
		-- ProductLine.UseSilenceDownload = true
	end
	--
	ProductLine.CheckAndriodPermission = false
	ProductLine.UseNation = "Indonesia"
	ProductLine.UseMainland = false
	ProductLine.efunRPIN 	= true
	ProductLine.UseTermsService = false
	ProductLine.UseSpeechType   = 2
	--
	ProductLine.UseSexGirl = true
elseif ConstantConfig.buildChannel == "611"
	or ConstantConfig.buildChannel == "612" then -- 新马服务器
	--
	if ClientLocalData.UserInfo.language == "0" then
		-- 首次启动根据设备语言
		if SdkMgr.CallGetPhoneLanguage() == "zh" then
			ClientLocalData.UserInfo.language = "1"
		else
			ClientLocalData.UserInfo.language = "7"
		end
	end
	-- 采用OBB形式，不再启动下载更新
	if cc.PLATFORM_OS_ANDROID == TargetPlatform then
		-- ConstantConfig.isMinPack = false
	end
	ProductLine.moFangSwitch = true
	ProductLine.UseNation = "Singapore"
	ProductLine.UseMainland = false
	ProductLine.efunXM 		= true
	ProductLine.UseTermsService = false
	ProductLine.UseSpeechType   = 2
	--
	ProductLine.UseSexGirl = true
elseif ConstantConfig.buildChannel == "621"
	or ConstantConfig.buildChannel == "622" then -- 欧美自营
	--
	ClientLocalData.UserInfo.language = "7"
	-- 采用OBB形式，不再启动下载更新
	if cc.PLATFORM_OS_ANDROID == TargetPlatform then
		-- ConstantConfig.isMinPack = false
	end
	ProductLine.moFangSwitch = false
	ProductLine.UseNation = "America"
	ProductLine.UseMainland = false
	ProductLine.UseTermsService = false
	ProductLine.UseSpeechType   = 2
	ProductLine.UseHWYMN 	= true
	--
	ProductLine.UseSexGirl = true
else
	--
	ClientLocalData.UserInfo.language = "1"
	--
	ProductLine.UseSilenceDownload = true
	ProductLine.UseSpeechType      = 1

	if ConstantConfig.buildChannel == "551"
	or ConstantConfig.buildChannel == "552" then
		ProductLine.UseBT = true
	end
	-- ProductLine.enableSendMsg = false
end

---------------------------- 特异化的规则 -------------------------------------------
-- 是否显示公告
function ProductLine.GetUseAnnouncement()
	if ProductLine.UseAnnouncement == nil then
		if SdkMgr.CallGetChannelId() == "22000100" then
			ProductLine.UseAnnouncement = true
		else
			ProductLine.UseAnnouncement = true
		end
	end

	return ProductLine.UseAnnouncement
end

-- 是否服务条款
function ProductLine.GetUseTermsService()
	if ProductLine.UseTermsService == nil then
		if     ConstantConfig.buildChannel == "741" 
			or ConstantConfig.buildChannel == "761" 
			or ConstantConfig.buildChannel == "511" 
			or ConstantConfig.buildChannel == "512" 
			or ConstantConfig.buildChannel == "611" 
			or ConstantConfig.buildChannel == "612"
			or ConstantConfig.buildChannel == "791"
			or ConstantConfig.buildChannel == "811"
			or ConstantConfig.buildChannel == "821"
			or ConstantConfig.buildChannel == "822"
			or ConstantConfig.buildChannel == "801" 
			or ConstantConfig.buildChannel == "831"
			or ConstantConfig.buildChannel == "832"
			or ConstantConfig.buildChannel == "841"
			or ConstantConfig.buildChannel == "842"
			or ConstantConfig.buildChannel == "851" then
			ProductLine.UseTermsService = false
		elseif SdkMgr.CallGetChannelId() == "22000120" 
			or SdkMgr.CallGetChannelId() == "22000121" 
			or SdkMgr.CallGetChannelId() == "22000125" 
			or SdkMgr.CallGetChannelId() == "22000126" 
			or SdkMgr.CallGetChannelId() == "22000127"
            or SdkMgr.CallGetChannelId() == "22000360"
			or SdkMgr.CallGetChannelId() == "22000361"
			or SdkMgr.CallGetChannelId() == "22000362"
			or SdkMgr.CallGetChannelId() == "22000363"
            or SdkMgr.CallGetChannelId() == "22000364"
            or SdkMgr.CallGetChannelId() == "22000365"
            or SdkMgr.CallGetChannelId() == "22000366"
            or SdkMgr.CallGetChannelId() == "22000370"
            or SdkMgr.CallGetChannelId() == "22000371"
            or SdkMgr.CallGetChannelId() == "22000440"
            or SdkMgr.CallGetChannelId() == "22000441" 
            or SdkMgr.CallGetChannelId() == "22000500" then
			ProductLine.UseTermsService = false
		else
			ProductLine.UseTermsService = true
		end
	end

	return ProductLine.UseTermsService
end

function ProductLine.CheckUseCustomImageRes(  )
	print("CheckUseCustomImageRes1")
	ProductLine.isUseCustomImage = false
	if 	ProductLine.UseBT or 
		SdkMgr.CheckCustomImageEnable() then
		print("CheckUseCustomImageRes2")
		ProductLine.isUseCustomImage = true
	end
end
