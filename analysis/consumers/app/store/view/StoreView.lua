
local StoreView = class("StoreView")

function StoreView:ctor()
    Utils.DebugLog("Store","StoreView:ctor()")
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/store.layout",true)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    layout:Hide()
    local box = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_item/box_item")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowStoreItem(event)
    end)

    local btn_refresh = wolf.UnitUIMgr:GetUINode(layout, "panel_content/img_bottom_tips_bg/btn_refresh")
    UIbtn.MakeBtn(btn_refresh, "town_hall_info_10", StoreMgr.TryToRefrshView)

    self.box_res = wolf.UnitUIMgr:GetUINode(layout, "panel_content/img_bottom_tips_bg/box_res")
    self.box_res:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowCurrency(event)
    end)
    --self.buy_tip_ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/store_buy_tip.layout",true)

    -- box:SetItemNum(8)

    self:UpdateBtn()
end

function StoreView:Destory(  )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function StoreView:ShowTopRedTip( tipDatas,targetIndex )

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local tab_store_tab = wolf.UnitUIMgr:GetUINode(layout, "tab_store_top")

    local target = nil
    local img_tip = nil
    local isShow = false
    if targetIndex then
        target = wolf.UnitUIMgr:GetUINode(tab_store_tab, self.toggles[targetIndex])
        img_tip = wolf.UnitUIMgr:GetUINode(target, "img_tip")
        isShow = tipDatas[1]

        if isShow then
            img_tip:Show()
        else
            img_tip:Hide()
        end

    else
        for i=1,#tipDatas do
            target = wolf.UnitUIMgr:GetUINode(tab_store_tab, self.toggles[i])
            img_tip = wolf.UnitUIMgr:GetUINode(target, "img_tip")
            isShow = tipDatas[i]
            if isShow then
                img_tip:Show()
            else
                img_tip:Hide()
            end
        end
    end

    local idx = tab_store_tab:GetTab()
    --屏蔽当前点击的icon
    target = wolf.UnitUIMgr:GetUINode(tab_store_tab, tostring(idx + 1))
    img_tip = wolf.UnitUIMgr:GetUINode(target, "img_tip")
    -- img_tip:Hide()
end

function StoreView:ShowTabButton( types ,idx )

    local typeNum = #types

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local tab_store_tab = wolf.UnitUIMgr:GetUINode(layout, "tab_store_top")
    local toggleBtn = wolf.UnitUIMgr:GetUINode(tab_store_tab, "1")
    local toggleWidth = toggleBtn:GetSize().x
    local totalWidth = tab_store_tab:GetSize().x
    local startX = (totalWidth - toggleWidth * typeNum) / 2

    local img_bg = wolf.UnitUIMgr:GetUINode(layout, "img_bg")

    if typeNum > 0 then
        idx = idx or 0
        self.toggles = {}
        for i=1,5 do
            toggleBtn = wolf.UnitUIMgr:GetUINode(tab_store_tab, tostring(i))
            if i > typeNum then
                toggleBtn:Hide()
            else
                self.toggles[#self.toggles + 1] = tostring(i)
                local label = wolf.UnitUIMgr:GetUINode(toggleBtn, "label")
                label:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("store_type_name_"..types[i]))
                toggleBtn:Show()
            end
        end
        tab_store_tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function ( event )
            local idx = event:GetData_int()
            StoreMgr.SwitchShopType(idx + 1)
        end)
        tab_store_tab:InitTab(idx)
        tab_store_tab:Show()
        img_bg:Show()

    else
        local label_title = wolf.UnitUIMgr:GetUINode(toggleBtn, "label")
        label_title:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("store_type_name_"..types[1]))
        img_bg:Hide()
        tab_store_tab:Hide()
        -- local pos = icon:GetLocalPos()
        -- pos.y = 20
    end
end

function StoreView:ShowStoreItem( event,index )
    if not StoreMgr.dataMgr then
        self:Destory()
        return
    end

    local idx = nil
    local ui = nil
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local box = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_item/box_item")

    if event then
        local item = event:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
        MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("store_buy_suc_tip"))
    end

    local data = StoreMgr.GetStoreDataByIdx(idx + 1)
    if not data then
        ui:Hide()
        return
    end

    local itemInfo = data.itemInfo
    local buyInfo = data.buyInfo[1]
    local boxImagName,boxBgName,nameBgName = self:GetQualityBoxImg(itemInfo.quality)
    local img_box_bg = wolf.UnitUIMgr:GetUINode(ui, "img_icon_bg")
    -- img_box_bg:SetImageInfo(boxBgName)

    local img_icon_box_bg = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_icon_box_bg")
    img_icon_box_bg:SetImageInfo(boxBgName)

    local develop = (itemInfo.type == SanItemType.TYPE_MATERIAL or itemInfo.type == SanItemType.TYPE_CHIP)
    develop = false
    local img_name_bg = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_name_bg")
    img_name_bg:SetImageInfo(nameBgName)

    local label_name = wolf.UnitUIMgr:GetUINode(img_name_bg, "label_name")
    -- label_name:SetTextStr(itemInfo.name.."X"..itemInfo.num)
    label_name:SetTextStr(itemInfo.name)
    Utils.UpdateFontColorByQuality(label_name, itemInfo["quality"], "new_")

    local item = wolf.UnitUIMgr:GetUINode(img_box_bg, "item")
    UIicon.SetItem(item,UIicon.StoreItem(itemInfo))

    local img_dot = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_tip_halo")

    if develop then
        img_dot:Show()
    else
        img_dot:Hide()
    end

    local img_tips_bg = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_tips_bg")
    img_tips_bg:Show()
    local label_tip = wolf.UnitUIMgr:GetUINode(img_tips_bg,"rich_tips")

    local tips = nil
    local state = true
    if itemInfo.pass then

        local textType = "new_ts1"
        local left = itemInfo.maxTimes - itemInfo.boughtTimes
        if left == 0 then
            textType = "new_ts1"
        end

        tips = Utils.GenerateHtmlStr(
            {"store_buy_tips_2", "new_ts1", 20},
            {" "..(itemInfo.maxTimes - itemInfo.boughtTimes).."/"..itemInfo.maxTimes, textType, 20}
        )

        if itemInfo.maxTimes == 0 then
            img_tips_bg:Hide()
        elseif itemInfo.isShowTimesTip then
            img_tips_bg:Show()
        elseif not itemInfo.isShowTimesTip then
            img_tips_bg:Hide()
        end

    else
        tips = Utils.GenerateHtmlStr(
            {itemInfo.limit, "new_ts4", 20}
        )
        item:SetUIState(false)
    end
        
    local img_buy_tip = wolf.UnitUIMgr:GetUINode(ui, "img_buy_tip")
    if itemInfo.maxTimes ~= 0 and itemInfo.boughtTimes == itemInfo.maxTimes then
        img_box_bg:SetUIState(false)
        state = false
        if not event then
            self:ShowBoughtAction(img_buy_tip)
        else
            img_buy_tip:Show()
        end
        img_dot:Hide()
    else
        img_box_bg:SetUIState(true)
        img_buy_tip:Hide()
    end

    if not itemInfo.pass then
        img_box_bg:SetUIState(false)
    end

    label_tip:SetTextStr(tips)
    local img_diamond_bg = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_diamond_bg")
    local bg_size = img_diamond_bg:GetSize()
    local totalWidth = 0
    local img_diamond = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_diamond_bg/img_diamond")

    if buyInfo.type == 1 and buyInfo.itemId == 0 then
        img_diamond:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
        img_diamond:SetImageInfo("icon_yuanbao")
        img_diamond:SetImageScale(0.6)
    else
        UIicon.SetIcon(img_diamond, buyInfo.type)
    end

    
    totalWidth = img_diamond:GetSize().x * img_diamond:GetLocalScale().x + 10
    local label = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_diamond_bg/label")
    label:SetTextStr(tostring(buyInfo.num))
    totalWidth = totalWidth + label:GetContentSize().x
    img_diamond:SetLocalPos(cc.p(10, img_diamond:GetLocalPos().y))
    label:SetLocalPos(cc.p(img_diamond:GetLocalPos().x + img_diamond:GetSize().x, label:GetLocalPos().y))

    local buyInfo = data.buyInfo[2]
    local img_other_bg = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_other_bg") 
    if buyInfo then
        local img_diamond = wolf.UnitUIMgr:GetUINode(img_other_bg,"img_diamond")

        if buyInfo.type == 1 and buyInfo.itemId == 0 then
            img_diamond:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
            img_diamond:SetImageInfo("icon_yuanbao")
            img_diamond:SetImageScale(0.6)
        else
            UIicon.SetIcon(img_diamond, buyInfo.type)
        end
        local label = wolf.UnitUIMgr:GetUINode(img_other_bg,"label")
        label:SetTextStr(tostring(buyInfo.num))
        img_diamond:SetLocalPos(cc.p(20, img_diamond:GetLocalPos().y))
        label:SetLocalPos(cc.p(img_diamond:GetLocalPos().x + img_diamond:GetSize().x, label:GetLocalPos().y))

        img_other_bg:Show()
    else
        img_other_bg:Hide()
    end
    -- local btn = wolf.UnitUIMgr:GetUINode(ui,"btn_item")
    buyInfo = data.buyInfo
    local data = clone(itemInfo)
    data.buyInfo = buyInfo
    local btn = wolf.UnitUIMgr:GetUINode(ui,"btn")
    btn:Hide()
    if state then
        if StoreMgr.curStoreType == StoreMgr.allStoreType.landMineWarStore 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.gossipStore 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.GloryStore 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.CrossServiceArena 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.CrossServiceNationTask 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.CrossServiceNationTaskET
        or StoreMgr.curStoreType == StoreMgr.allStoreType.GoldSoul 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.chariotStore 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.GreenSuits 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.BuleSuits 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.PurpleSuits 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.OrangeSuits 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.RedSuits then
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
                if data.chariotNotice and not StoreMgr.ignoreTip then
                    StoreMgr.confirmCalBack = function ( ... )
                        StoreMgr.ignoreTip = true
                        StoreMgr.TryToBuyItemByIndex(idx + 1)
                    end
                    StoreMgr.view:ShowTipsByIdx(3,nil,data.chariotNotice)
                    return
                end
                StoreMgr.TryToBuyItemByIndex(idx + 1)
            end)
            btn:Show()
            UIInfoTip.UnRegisterItemInfo(ui)
        else
            local ret = UIInfoTip.RegisterItemInfo( ui,200,"click",data,function ( ... )
                if not itemInfo.pass then
                    MessageInfo.ShowMsgError(itemInfo.limit)
                    return
                end
                if data.chariotNotice and not StoreMgr.ignoreTip then
                    StoreMgr.confirmCalBack = function ( ... )
                        StoreMgr.ignoreTip = true
                        StoreMgr.TryToBuyItemByIndex(idx + 1)
                    end
                    StoreMgr.view:ShowTipsByIdx(3,nil,data.chariotNotice)
                    return
                end
                StoreMgr.TryToBuyItemByIndex(idx + 1)
            end )
        end
    else
        UIInfoTip.UnRegisterItemInfo(ui)
    end
end

function StoreView:UpdateBtn()
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local box = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_item/box_item")

    --arror
    local left = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_item/panel_left_btn/btn")
    local right = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_item/panel_right_btn/btn")
    right:SetUIState(true)

    left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        box:SetCurScroll(box:GetCurScroll()-115, false)
    end)
    right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        box:SetCurScroll(box:GetCurScroll()+115, false)
    end)

    local function BoxChangeScroll(event)
        local isTail = box:IsOnTail()
        local isHead = box:IsOnHead()
        if isTail and isHead then
            right:SetUIState(false)
            left:SetUIState(false)
        elseif isHead and not isTail then
            right:SetUIState(true)
            left:SetUIState(false)
        elseif isTail and not isHead then
            right:SetUIState(false)
            left:SetUIState(true)
        elseif not isTail and not isHead then
            right:SetUIState(true)
            left:SetUIState(true)
        end
        local num = box:GetItemNum()
        if num < 10 then
            left:SetUIState(false)
            right:SetUIState(false)
        end
    end
    box:GetScroll():SendEvtWhenChange()
    box:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, BoxChangeScroll)
    BoxChangeScroll()
end

function StoreView:ShowBoughtAction( target )

    if not target then
        return
    end

    target:Show()
    local size = target:GetSize()
    local pos = target:GetLocalPos()
    local anchor_point = target:GetAnchorPoint()
    local label = wolf.UnitUIMgr:GetUINode(target, "label")
    if anchor_point.x ~= 0.5 then
        target:SetAnchorPoint(cc.p(0.5,0.5))
        target:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
        label:SetAnchorPoint(cc.p(0.5,0.5))
    end
    
    target:SetLocalScale(cc.p(1.8,1.8))
    local scale = wolf.DoScaleTo:Create(0.4, 1.0)
    -- local move = wolf.DoMoveTo:Create(durtion, _pos)

    -- local spawn = wolf.DoSpawn:Create(scale, move)
    target:RunAction(scale)
end



local tip_type = {charge = 1,refresh = 2,other = 3}

function StoreView:ShowTipsByIdx( statue,cost,text,cost_type,cost_data )
    local btnStr = nil
    local tipStr = nil
    local title = "   " 
    if statue == tip_type.charge then
        -- local data,datas = StoreMgr.GetCostInfo()
        -- if cost_type then
        --     for i=1,#datas do
        --         local temp = datas[i]
        --         if temp.type == cost_type then
        --             data = temp
        --             break
        --         end
        --     end
        -- else
        --     cost_type = data.type
        -- end
        
        -- if cost_type == 1 then
        --     tipStr =  Utils.GenerateHtmlStr({"san_slg_common_charge_tip", "new_common", 35})--
        -- else
        --     tipStr = Utils.GenerateHtmlStr({string.format(wolf.TranslateMgr:GetInstance():GetText("store_buy_charge_tip"),data.name), "new_common", 35})
        -- end

        -- PageMgr.OpenView("src.app.common.view.UIDialogMoney", Common.Pack(1, tipStr,cost_type,cost_data))

        if not cost_type then
            cost_type = data.type
        end

        if cost_type == 1 then
            PageMgr.OpenMgr("ChargeMgr")
        elseif cost_type == 2 then
            PageMgr.OpenMgr("SacrificeMgr")
        else
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SacrificeRwdData(cost_data)))
        end
        return

    elseif statue == tip_type.refresh then
        btnStr = wolf.TranslateMgr:GetInstance():GetText("town_hall_info_13")
        tipStr = Common.DialogBox_Str(
                "store_refresh_tip", 
                Common.DialogBox_pic(12, cost))
        title =  wolf.TranslateMgr:GetInstance():GetText("store_refresh_title")
    elseif statue == tip_type.other then
        btnStr = wolf.TranslateMgr:GetInstance():GetText("town_hall_button_info_3")
        tipStr =  Utils.GenerateHtmlStr({text or "san_slg_common_charge_tip", "new_common", 35})--
    else
        btnStr = wolf.TranslateMgr:GetInstance():GetText("town_hall_button_info_3")
        tipStr = Common.DialogBox_Str(
                "store_tip_buy", 
                Common.DialogBox_pic(12, cost))
    end

    -- local msg_data = Common.DialogBox_Str(
    --             "hero_buy_skill_point", 
    --             Common.DialogBox_num(20),
    --             Common.DialogBox_pic(12, self.skills_info.cost))
    -- local str = string.format(Utils.GetString("hero_buy_skill_point_vip_limit"), 
    --                                         self.skills_info.vipLv, 
    --                                         self.skills_info.remainBuyTimes)
    -- local txt2 = Common.DialogBox_Str2(str)
    PageMgr.OpenView("src.app.common.view.UIDialogBox", 
        Common.Pack(title, tipStr, nil--[[txt2]], btnStr, StoreMgr.ConfirmCal))

end

function StoreView:RefreshViewByDatas( datas,itemNum,refreshData )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local box = wolf.UnitUIMgr:GetUINode(layout,"panel_content/panel_item/box_item")
    box:SetItemNum(itemNum)
    
    local data = nil
    local _idx = nil
    for i=1,itemNum do
        data = StoreMgr.GetStoreDataByIdx(i).itemInfo
        if StoreMgr.MatchTargetId(data.itemId) then
            _idx = i - 1
            break
        end
    end
    
    -- print("StoreView:RefreshViewByDatas")
    -- print(_idx)
    if _idx then
        _idx = math.floor(_idx / 2)
        box:SetFirstItem(_idx)
    end
    -- box:RefreshItem()

    local data = datas[1]
    local costType = data.type
    local costNum = data.num

    local refreshTime = refreshData.refreshTime
    local canRefresh = refreshData.canRefresh
    local label_reset_tip = wolf.UnitUIMgr:GetUINode(layout,"panel_content/img_bottom_tips_bg/label_reset_tip")
    label_reset_tip:Hide()
    if StoreMgr.curStoreType == StoreMgr.allStoreType.GloryStore 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.CrossServiceArena 
        -- or StoreMgr.curStoreType == StoreMgr.allStoreType.CrossServiceNationTask 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.CrossServiceNationTaskET 
        or StoreMgr.curStoreType == StoreMgr.allStoreType.GoldSoul
        then
        refreshTime = nil
        canRefresh = false
        label_reset_tip:Show()
    end  

    local img_res_bg = wolf.UnitUIMgr:GetUINode(layout,"panel_content/img_bottom_tips_bg/img_diamond_bg")
    if costType then
       self:ShowCurrencyByNum(datas)
        local num = 5
        local richStr = Utils.GenerateHtmlStr(
                {"store_refresh_time_tip_1", "new_ts3", 24},
                {tostring(num), "new_ts3", 24},
                {"store_refresh_time_tip_2", "new_ts3", 24}
                )
        local rich_reset_tip = wolf.UnitUIMgr:GetUINode(layout,"panel_content/img_bottom_tips_bg/rich_reset_tip")
        rich_reset_tip:SetTextStr(richStr)

        local type = StoreMgr.curStoreType
        local label_cost_tip = wolf.UnitUIMgr:GetUINode(layout,"panel_content/img_bottom_tips_bg/label_tips")
        label_cost_tip:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("store_tips_1"),wolf.TranslateMgr:GetInstance():GetText("store_type_name_"..type)))
        self:SetTimerUI(refreshTime)

        local btn_refresh = wolf.UnitUIMgr:GetUINode(layout,"panel_content/img_bottom_tips_bg/btn_refresh")

        rich_reset_tip:Hide()
        -- if refreshTime then
        --     rich_reset_tip:Hide()
        -- else
        --     rich_reset_tip:Show()
        -- end

        if not canRefresh then
            btn_refresh:Hide()
        else
            btn_refresh:Show()
        end
    else
        img_res_bg:Hide()
    end

    layout:Show()
end

function StoreView:ShowCurrencyByNum( datas )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    self.res_datas = datas
    self.box_res:SetItemNum(#self.res_datas)
end

function StoreView:ShowCurrency( event )
    local idx = nil
    local ui = nil
    local box = self.box_res
    
    if event then
        local item = event:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
        -- MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("store_buy_suc_tip"))
    end
    local data = self.res_datas[idx + 1]
    local img_diamond = wolf.UnitUIMgr:GetUINode(ui,"img_diamond_box/img_diamond")
    local box = wolf.UnitUIMgr:GetUINode(ui,"img_diamond_box")
    local label_cost = wolf.UnitUIMgr:GetUINode(ui,"label")
    label_cost:SetTextStr(tostring(data.num))
    UIicon.SetIcon(img_diamond, data.type)
    img_diamond:SetLocalPos(cc.p(box:GetSize().x / 2 - img_diamond:GetSize().x / 2,box:GetSize().y / 2 - img_diamond:GetSize().y / 2))

end

function StoreView:HideCurrency( )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local img_res_bg = wolf.UnitUIMgr:GetUINode(layout,"panel_content/img_bottom_tips_bg/img_diamond_bg1")
    img_res_bg:Hide()
    local img_res_bg = wolf.UnitUIMgr:GetUINode(layout,"panel_content/img_bottom_tips_bg/img_diamond_bg2")
    img_res_bg:Hide()
end

function StoreView:ShowRefreshEffects( )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local box = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_item/box_item")

    local fade_out = wolf.DoFadeOut:Create(0)
    local fade_in = wolf.DoFadeIn:Create(1)
    local action = wolf.DoSequence:Create(fade_out,fade_in)
    box:RunAction(action)
end

function StoreView:SetTimerUI( leftTime)

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local ui_timer = wolf.UnitUIMgr:GetUINode(layout, "panel_content/img_bottom_tips_bg/timer_refresh")
    if not leftTime then
        ui_timer:Hide()
        return
    end
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, nil)
    local totalMilsec = 2 * 24 * 3600 * 1000
    -- Utils.DebugLog("Store","SetTimerUI")
    -- Utils.DebugLog("Store",totalMilsec)
    -- Utils.DebugLog("Store",leftTime)
    ui_timer:Show()
    -- ui_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
    ui_timer:SetProgressTime(totalMilsec/1000)
    ui_timer:SetMaxNum(totalMilsec)
    ui_timer:SetCurNum(leftTime, true)
    ui_timer:SetCurNum(0, false)
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, StoreMgr.LoadViewInfo)
end

function StoreView:GetQualityBoxImg(quality)
    if nil == quality or 0 == quality or 1 == quality then
        return "icon_daoju_120_white","common_buzhen_di1","common_buzhen_xian1"
    elseif 2 == quality then
        return "icon_daoju_120_green","common_buzhen_di2","common_buzhen_xian2"
    elseif 3 == quality then
        return "icon_daoju_120_blue","common_buzhen_di3","common_buzhen_xian3"
    elseif 4 == quality then
        return "icon_daoju_120_purple","common_buzhen_di4","common_buzhen_xian4"
    elseif 5 == quality then
        return "icon_daoju_120_orange","common_buzhen_di5","common_buzhen_xian5"
    elseif 6 == quality then
        return "icon_daoju_120_red","common_buzhen_di6","common_buzhen_xian6"
    else
        return "icon_daoju_120_white","common_buzhen_di1","common_buzhen_xian1"
    end
end

function StoreView:GetNameBgByQuality( quality )
    if nil == quality or 0 == quality or 1 == quality then
        return "common_pinzhi_white"
    elseif 2 == quality then
        return "common_pinzhi_green"
    elseif 3 == quality then
        return "common_pinzhi_blue"
    elseif 4 == quality then
        return "common_pinzhi_purple"
    elseif 5 == quality then
        return "common_pinzhi_orange"
    elseif 6 == quality then
        return "common_pinzhi_red"
    else
        return "common_pinzhi_hui"
    end
end

function StoreView:SetTips( tips )


end

return StoreView
