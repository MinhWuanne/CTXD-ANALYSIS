local UIPowerAccess = class("UIPowerAccess", require "src.app.common.view.UIDialogNew")

function UIPowerAccess:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.POWER_TYPE = {STRENGTH_HERO = 0, STRENGTH_EQUIP = 1, STRENGTH_TREASURE = 2,
    					STRENGTH_MASTER = 3, STRENGTH_LINER = 4, STUDY_TECH = 5}
    self.accessData = {}
	self._tab_txt = {"hero_strength", "equipment_strength_master", "treasure_strength_master", 
						"equip_strength_master", "title_qianhualiansuo", "tech_research_technology"}
	self.scroll = {0, 0, 0, 0, 0, 0}
	self.cur_page = 0
	self.first_show = true

    self.layout 	= wolf.UnitUIMgr:GetInstance():GetUIMult("Data/Art/Layout/power_info.layout")
    self.ui 		= wolf.UnitUIMgr:GetUINode(self.layout, "layout_power/root")
    self.img_hero 	= wolf.UnitUIMgr:GetUINode(self.ui, "img_hero")
    self.panel_tab 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    self.page 		= wolf.UnitUIMgr:GetUINode(self.ui, "page")

    self.tabs = UITab.MakeTabVerDlg(self.panel_tab, 213, 495, self._tab_txt)
    self.tabs:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt)
        self:_SwitchTabs(evt)
    end)

    self.page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Show, function(evt_data) 
        self:OnPageScrollShow(evt_data)
    end)

    self.page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Hide, function(evt_data) 
        self:OnPageScrollHide(evt_data)
    end)

    self.ui:Hide()

    self.funcData = Config.GetData("func")
end

function UIPowerAccess:Start()
    local function Recv(evt_data)
        if self.isOver then return end

        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	self.accessData = recv_data.data
            self:_UpdateUI()
    		self.tabs:InitTab(0)
    		self.super.Start(self, self.ui, "item_access_title_power", true, true, false)
        end
    end
	Network.Send_A("player@getStrongerWays", {}, Recv)
end

function UIPowerAccess:Over()
    if self.ui then
        self:ReturnUserNode()
        self.super.Over(self)
        self.ui = nil
    end
end

function UIPowerAccess:OnHideOver()
    self.super.OnHideOver(self)
    wolf.UnitUIMgr:GetInstance():RemoveUIMult(self.layout)
end

function UIPowerAccess:_SwitchTabs(evt)
    local index = evt:GetData_int()
    if index == self.cur_page then return end
    if self.first_show then return end
	self.page:RemoveEventLua(Evt.Evt_Core_UI_Box_Page_Show)
	self.page:RemoveEventLua(Evt.Evt_Core_UI_Box_Page_Hide)
    -- if 0 == index then
    -- 	self.page:SetCurScroll(0)
    -- else
    -- 	if self.cur_page >= index then
    -- 		local height = 0
    -- 		for i = self.cur_page-1, index, -1 do
    -- 			height = height + self.page:GetPageControl(i):GetSize().y
    -- 		end
    -- 		self.page:SetCurScroll(self.page:GetCurScroll()-height)
    -- 	else
    -- 		local height = 0
    -- 		for i = self.cur_page, index-1 do
    -- 			height = height + self.page:GetPageControl(i):GetSize().y
    -- 		end
    -- 		self.page:SetCurScroll(self.page:GetCurScroll()+height)
    -- 	end
    -- end
    self.page:SetCurScroll(self.scroll[index])
    self.page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Show, function(evt_data) 
        self:OnPageScrollShow(evt_data)
    end)
    self.page:AddEventLua(Evt.Evt_Core_UI_Box_Page_Hide, function(evt_data) 
        self:OnPageScrollHide(evt_data)
    end)
    self.cur_page = index
end

function UIPowerAccess:_UpdateUI()
	for i = 0, 5 do
		local _tAccess = self.accessData[tostring(i)]
		local items_list = {}
		local title = wolf.UnitUIMgr:CreateUITemplate("panel_power_access_title")
		local img_title = wolf.UnitUIMgr:GetUINode(title, "img_title")
		wolf.UnitUIMgr:GetUINode(img_title, "lbl_title"):SetTextStr(self._tab_txt[i+1])
		table.insert(items_list, title)

		for _, data in ipairs(_tAccess) do
			local accessTips   = data.accessTips  -- 跳转
			local from_name    = data.formPointName
			local isOpend      = data.opened
			local funcId 	   = data.limitFunc
			local item_data	   = {["type"] = data.type, ["itemId"] = data.itemId, ["pic"] = data.pic}

			local item = wolf.UnitUIMgr:CreateUITemplate("panel_power_access_item")
			local con_state = wolf.UnitUIMgr:GetUINode(item, "container_state")
	        UIbtn.MakeBtn(con_state:GetControlByIndex(0), "item_access_jump", function()
	            JumpMgr.Jump(accessTips)
	        end)
            local reason = self:GetUnOpenReason(funcId)
	        wolf.UnitUIMgr:GetUINode(con_state:GetControlByIndex(1), "label"):SetTextStr(reason)
			local icon = wolf.UnitUIMgr:GetUINode(item, "icon")
	        UIicon.SetItem(icon, UIicon.PowerItemRwd(item_data))
			wolf.UnitUIMgr:GetUINode(item, "lbl_name"):SetTextStr(from_name or "")
			con_state:SetIndex(isOpend and 0 or 1)
			table.insert(items_list, item)
			item:SetLocalDeltaPos(cc.p(0, 11))
		end
        local access_item = UIHelper.InitWithSize(items_list, nil, nil, nil, nil, 0)
        self.page:AddPage(access_item)
	end
    for i = 1, 2 do
    	self.page:AddPage(180)
    end
    local scroll_len = self.page:GetScrollLength()
    local _tSize = {}
    for i = 0, 5 do
    	table.insert(_tSize, self.page:GetPageControl(i):GetSize().y)
    end
    self.scroll[0] = 0
    self.scroll[1] = _tSize[1]
    self.scroll[2] = _tSize[1] + _tSize[2]
    self.scroll[3] = _tSize[1] + _tSize[2] + _tSize[3]
    self.scroll[4] = _tSize[1] + _tSize[2] + _tSize[3] + _tSize[4]
    self.scroll[5] = _tSize[1] + _tSize[2] + _tSize[3] + _tSize[4] + _tSize[5]
	self.first_show = false
end

function UIPowerAccess:GetUnOpenReason(funcId)
    for _, v in pairs(self.funcData) do
        if tonumber(v.func_id) == funcId then
            return v.conditions
        end
    end
    return ""
end

function UIPowerAccess:OnPageScrollShow(evt)
    local page = evt:GetData_int()
    if self.first_show then return end
    if self.cur_page < page then return end
    if page > 5 then return end
    self.cur_page = page

    self.tabs:RemoveEventLua(Evt.Evt_Core_UI_Tab_Change)
    self.tabs:SetTab(page)
    self.tabs:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt)
        self:_SwitchTabs(evt)
    end)
end

function UIPowerAccess:OnPageScrollHide(evt)
    local page = evt:GetData_int()
    if self.first_show then return end
    if self.cur_page < page then return end
    if page > 5 then return end
    self.cur_page = (page == 5 and 5 or page + 1)
    self.tabs:RemoveEventLua(Evt.Evt_Core_UI_Tab_Change)
    self.tabs:SetTab(page + 1)
    self.tabs:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt)
        self:_SwitchTabs(evt)
    end)
end

return UIPowerAccess