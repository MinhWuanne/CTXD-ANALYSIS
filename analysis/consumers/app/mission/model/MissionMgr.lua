 MissionMgr = tableEx("MissionMgr",MissionMgr)

 MissionType = 
 {
    --功勋任务相关的内容复用之前的代码
    MainTask         = 3,  --主线任务
    BranchTask       = 10, --支线任务
    AchievementTask  = 4,  --成就任务
    DailyTask        = 5,  --日常任务
 }

 MissionState =
 {
    UnAccepted = 1, --没有接受
    Carring = 2, --正在进行中
    Finished = 3, --完成了，并且已经领取了奖励
    Failed = 4, --失败
 }
 -- 1 还没有接受;  2 进行中;  3 完成（领取奖励) 4 失败 */

 MissionBarConstant = 
 {
    BarWidth = 300,
    ContentSize_Title = 18,
    ContentSize_1 = 18,
    ContentSize_2 = 18,
    ParticleSpeed = 200, --粒子特效的速度
    NewEffectFileName = "Data/Art/DragonBones/xinzeng/xinzeng.xml",
    NewEffectImageName = "00xinzeng/xinzen",
    FinishEffectFileName = "Data/Art/DragonBones/xinzeng/xinzeng.xml",
    FinishEffectImageName = "00xinzeng/xinzen",
 }

 MissionActiveState = 
 {
    UnReach = 0, --未达成
    Finish = 1, --已经达成
    GetReward = 2, --已领奖
 }

 MissionMgr.TaskInfo = {}
 --如果存在国家任务，那么只有国家任务最后胜利的时候才会显示在任务栏
 MissionMgr.nation_task_is_win = false
 MissionMgr.NationTask = {}

 require "src.app.mission.view.MissionBar"

 function MissionMgr.Init()
     MissionMgr.TaskInfo = {}
     MissionMgr.nation_task_is_win = false
     MissionMgr.NationTask = {}
     MissionMgr.hasWork = false
     Utils.SetLogTagEnable( "MissionMgr",false )
     MissionMgr.top_task = {}
 end

 function MissionMgr.Free()
     MissionMgr.TaskInfo = nil
     MissionMgr.nation_task_is_win = false
     MissionMgr.NationTask = {}
     MissionMgr.hasWork = nil
     MissionMgr.top_task = {}
 end

 function MissionMgr.Start()
    MissionMgr.hasWork = true
    --
    MissionBar.Start()
    MissionMgr.JudgeUnLock()
 end

 function MissionMgr.Over()
    MissionBar.Over()
    MissionMgr.TaskInfo = {}
    --
    MissionMgr.hasWork = false
 end

 function MissionMgr.JudgeUnLock()
    if MissionMgr.hasWork then
        MissionMgr.TaskInfo = {}
        --先判断是否解锁
        print("MissionMgr.JudgeUnLock")
        print(tostring(UnLockMgr.GetUnLockState(UnLock.TASK)))
        if true == UnLockMgr.GetUnLockState(UnLock.TASK) then
            MissionMgr.GetTaskList(MissionType.MainTask)
            -- MissionMgr.GetTaskList(MissionType.BranchTask)
            local function Callback()
                MissionBar.UpdateUI()
            end
            FeatMgr.InitFeatTask(Callback)
        end
    end
 end

 function MissionMgr.AddTopTask( task )
    MissionMgr.top_task[#MissionMgr.top_task + 1] = task
 end

 function MissionMgr.ClearTopTask( )
     MissionMgr.top_task = {}
 end

 function MissionMgr.ShowMissionBar()
    local panel_feat = MainUI.GetPanelByKey("feat")
    local panel_feat_task = wolf.UnitUIMgr:GetUINode(panel_feat, "panel_feat_task")
    local panel_world_task = wolf.UnitUIMgr:GetUINode(panel_feat, "panel_world_task")
    if nil == MissionBar.ui or ( panel_feat:IsVisible() and  not panel_feat_task:IsVisible()  and not panel_world_task:IsVisible() ) then return end
    MissionBar.ui:Show()
    MissionBar.UpdateUI()
 end

 function MissionMgr.HideMissionBar()
    if nil == MissionBar.ui then return end
    MissionBar.ui:Hide()
 end

 function MissionMgr.GetMissionBarBtn()
    if nil ~= MissionBar.box then
        local temPanel = MissionBar.box:GetPageControl(0)
        MissionBar.box:LockScroll()
        if nil ~= temPanel then
            local button = wolf.UnitUIMgr:GetUINode(temPanel, "PushButton_mission/btn")
            return button
        end
    end
    return nil
 end

function MissionMgr.ScrollToDes(missionType, vid)
    MissionView:ScrollToDes(missionType, vid)
end

 --跳转到目标
 function MissionMgr.JumpToDestination(destination)
    if nil ~= destination and "" ~= destination then
        if "ThreeKindomBattleScene" == destination then
            if false == ValueModify.GetValue(ValueModify.type.contendOpen) then
                ThreeKindomBattleMgr.GetTips()
                return
            end
        end
        JumpMgr.Jump(destination)
    end
 end

local function TransformTaskInfo( statisticTask ,type )
    local data = TrackerMgr.GetTaskTemplateData()
    if MissionState.Carring == statisticTask.state and false == statisticTask.completed then
        data.state = TrackerMgr.TrackerMissionState.Begin
    elseif MissionState.Finished == statisticTask.state or true == statisticTask.completed then
        data.state = TrackerMgr.TrackerMissionState.Success
    elseif MissionState.Failed == statisticTask.state then
        data.state = TrackerMgr.TrackerMissionState.Failure
    end

    if type == MissionType.MainTask then
        data.des = wolf.TranslateMgr:GetInstance():GetText("mission_mission_main_2")..":"
    else
        data.des = wolf.TranslateMgr:GetInstance():GetText("mission_mission_branch")..":"
    end
    Utils.DebugLog("MissionMgr","TransformTaskInfo")
    Utils.DebugLog("MissionMgr",statisticTask)
    data.id = statisticTask.taskVid
    data.name = statisticTask.intro
    if not data.name then
        data.name = statisticTask.name
    end

    data.name = data.name or " "

    return data
end

 --网络数据
 function MissionMgr.GetTaskList(taskType)
    local function InitTaskList(taskList, data)
        --按照如下的方式组织数据
        for _, task in ipairs(data) do
            taskList[tostring(task.taskType).."_"..tostring(task.taskVid)] = task
        end
    end
    
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if MissionType.MainTask == taskType or MissionType.AchievementTask == taskType or MissionType.DailyTask == taskType or MissionType.BranchTask == taskType then
                InitTaskList(MissionMgr.TaskInfo, recv_data.data.tasks)
                MissionBar.AddUpdateCommand()
                -- 对主线任务进行统计
                for _, statisticTask in ipairs(recv_data.data.tasks) do
                    local data = TransformTaskInfo(statisticTask,MissionType.MainTask)
                    TrackerMgr.RecordingTask( data ,true )
                end
            end
        else

        end
    end

    local net_msg = {}
    net_msg["type"] = taskType
    Network.Send_A("task@getList", net_msg, Recv)
 end

 function MissionMgr.GetNationTaskInfo(data)
    local taskInfo = {}
    if WTag.TASK_GSCC == data.taskId then
        taskInfo.taskName = data.taskData1.taskName
    elseif WTag.TASK_KJKT == data.taskId or WTag.TASK_MZRQ == data.taskId then
        local taskData = nil
        if WTag.TASK_KJKT == data.taskId then
            taskData = data.taskData2
        else
            taskData = data.taskData3
        end
        taskInfo.taskName = taskData.taskName
        taskInfo.requestId = taskData.requestId
        taskInfo.requestName = taskData.requestName
        taskInfo.currVal = taskData.currVal
        taskInfo.needVal = taskData.needVal
    end
    MissionMgr.NationTask[tostring(data.taskId)] = taskInfo
 end

 --推送 国家任务
 function MissionMgr.NationTaskChange(data)
    for taskId, taskInfo in pairs(MissionMgr.NationTask) do
        if WTag.TASK_GSCC == taskId then --不会收到该消息
            
        elseif WTag.TASK_KJKT == taskId or WTag.TASK_MZRQ == taskId then
            taskInfo.requestId = data.requestId
            taskInfo.requestName = data.requestName
            taskInfo.currVal = data.currVal
            taskInfo.needVal = data.needVal
        end
    end
 end

--推送 国家任务结束
 function MissionMgr.NationTaskEnd(data)
    MissionMgr.nation_task_is_win = data.isWin
 end

 --推送 任务进度发生改变
 function MissionMgr.TaskRequestChange(data)
    --在push到来之前，必须保证大的数据已经建立
    if MissionType.MainTask == data.taskType or MissionType.AchievementTask == data.taskType or MissionType.DailyTask == data.taskType then
        if 0 ~= table.nums(MissionMgr.TaskInfo) then
            local temTask = MissionMgr.TaskInfo[tostring(data.taskType).."_"..tostring(data.taskVid)]
            if nil ~= temTask then
                --修改数据
                for _,request in ipairs(temTask.requestList) do
                    if data.requestId == request.requestId then
                        request.requestName = data.requestName
                        request.currVal = data.currVal
                        request.needVal = data.needVal
                        temTask.completed = data.completed
                        --判断是否完成，显示红点
                        break
                    end
                end
                --更新UI
                MissionBar.AddUpdateCommand()
            end
        end
    elseif FeatMgr.Feat_Task_Type_Daily == data.taskType or FeatMgr.Feat_Task_Type_Quest == data.taskType or data.taskType == 10 then
        --功勋任务 复用原来的代码处理
        FeatMgr.RecvTaskQuestChange(data)
        if MissionBar.tip and data.taskType == 10 then
            MissionBar.tip.AddChangeTaskId(data.taskVid)
        end
        return
    end
 end

 --推送 有新任务或者任务的状态发生改变
 function MissionMgr.TaskStateChange(data)
    Utils.DebugLog("MissionMgr",tostring(data.taskType == 10))
    if MissionType.MainTask == data.taskType or MissionType.AchievementTask == data.taskType or MissionType.DailyTask == data.taskType then
        if 0 ~= table.nums(MissionMgr.TaskInfo) then                
            if MissionType.MainTask == data.taskType then
                MissionMgr.TaskInfo[tostring(data.taskType).."_"..tostring(data.taskVid)] = data
                --更新UI
                MissionBar.UpdateUI()
            end
        end
    elseif FeatMgr.Feat_Task_Type_Daily == data.taskType or FeatMgr.Feat_Task_Type_Quest == data.taskType or data.taskType == 10 then
        --功勋任务 复用原来的代码处理
        FeatMgr.RecvTaskChange(data)

        if MissionBar.tip and data.taskType == 10 then
            MissionBar.tip.AddChangeTaskId(data.taskVid)
        end
        MissionBar.UpdateUI()
    end
    --任务统计
    local task_info = TransformTaskInfo(data, data.taskType)
    TrackerMgr.RecordingTask( task_info,true )
 end

 --推送 活跃度
 function MissionMgr.DailyLiveness(data)
   MissionMgr.DailyLive = data.dailyLive
   MissionViewMgr.SetActiveUI()
 end

 --领取任务奖励
 function MissionMgr.GetTaskReward(taskType, vid, callback)
    local function ShowReward()
        GuideMgr.OnChangePage()
    end
    
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            ShowReward(recv_data.data.rewardList)
            if nil ~= callback then
                callback()
            end
        else
            MissionMgr.JudgeUnLock()
        end
    end
    local net_msg = {}
    net_msg["type"] = taskType
    net_msg["vid"] = vid
    Network.Send_A("task@getRewards", net_msg, Recv)
    -- if taskType == FeatMgr.Feat_Task_Type_Quest then
    --     Network.Send_A("task@getRewards", net_msg, Recv)
    --      -- FeatMgr.TryToFinishQuestById(vid, ShowReward)
    -- else
    --     local net_msg = {}
    --     net_msg["type"] = taskType
    --     net_msg["vid"] = vid
    --     Network.Send_A("task@getRewards", net_msg, Recv)
    -- end
 end