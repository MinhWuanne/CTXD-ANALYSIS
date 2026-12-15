MissionViewMgr = tableEx("MissionViewMgr")

MissionViewType = 
{
    Daily_Task       = 5,  --日常任务

    Task_Main        = 3,  --主线任务
    Task_Branch      = 10, --支线任务
    Task_Achievement = 4,  --成就任务
}

MissionPanelConstant =
{
    RewardMaxNum     = 2, --任务奖励的最大数量
    ActiveLevelNum   = 5, --活跃度一共五档
    ActiveLine_0     = "renwu_huoyuedu_weidacheng",
    ActiveLine_1     = "renwu_huoyuedu_30",
    ActiveLine_2     = "renwu_huoyuedu_60",
    ActiveLine_3     = "renwu_huoyuedu_90",
    ActiveLine_4     = "renwu_huoyuedu_120",
    ActiveLine_5     = "renwu_huoyuedu_150",
    ActiveTip_0      = "renwu_huoyuedu_dian_weidacheng",
    ActiveTip_1      = "renwu_huoyuedu_dian30",
    ActiveTip_2      = "renwu_huoyuedu_dian60",
    ActiveTip_3      = "renwu_huoyuedu_dian90",
    ActiveTip_4      = "renwu_huoyuedu_dian120",
    ActiveTip_5      = "renwu_huoyuedu_dian150",
    ChestActionSpeed = 100, --宝箱动画的速度
    ChestImageName   = "Mission_complete", --宝箱动画使用的资源名称
}

--引导特殊使用字段类型(勿删)
MissionViewMgr.GuideLoignType = 20
MissionViewMgr.GuideUp14Type  = 20001

function MissionViewMgr.Init()
    MissionViewMgr.view_mission    = nil
    MissionViewMgr.view_rank       = nil
end

function MissionViewMgr.Free()
    MissionViewMgr.view_mission    = nil
    MissionViewMgr.view_rank       = nil

    MissionViewMgr.update_times    = nil
    MissionViewMgr.daily_dirty     = nil
    MissionViewMgr.task_dirty      = nil

    MissionViewMgr.DailyTask       = nil
    MissionViewMgr.DailyLive       = nil
    MissionViewMgr.TaskMain        = nil
    MissionViewMgr.TaskBranch      = nil
    MissionViewMgr.TaskAchievement = nil
end

function MissionViewMgr.Start()
    MissionViewMgr.view_mission    = nil
    MissionViewMgr.view_rank       = nil

    MissionViewMgr.update_times    = 1
    MissionViewMgr.daily_dirty     = false
    MissionViewMgr.task_dirty      = false

    MissionViewMgr.DailyTask       = {}
    MissionViewMgr.DailyLive       = {}
    MissionViewMgr.TaskMain        = {}
    MissionViewMgr.TaskBranch      = {}
    MissionViewMgr.TaskAchievement = {}

    MissionViewMgr.GetMissionViewData(MissionViewType.Daily_Task)
    MissionViewMgr.GetMissionViewData(MissionViewType.Task_Main)
    MissionViewMgr.GetMissionViewData(MissionViewType.Task_Branch)
    MissionViewMgr.GetMissionViewData(MissionViewType.Task_Achievement)

    MissionViewMgr.ShowMissionView()

    AppUser.AddUpdate("MissionViewMgr", MissionViewMgr.Update)
    AppUser.AddPush("push@dailyLiveness", "MissionViewMgr", MissionViewMgr.DailyLivenessChange)
    AppUser.AddPush("push@taskRequestChange", "MissionViewMgr", MissionViewMgr.TaskRequestChange)
    AppUser.AddPush("push@taskChange", "MissionViewMgr", MissionViewMgr.TaskStateChange)
end

function MissionViewMgr.Over()
    AppUser.RemoveUpdate("MissionViewMgr")
    AppUser.RemovePush("push@dailyLiveness", "MissionViewMgr")
    AppUser.RemovePush("push@taskRequestChange", "MissionViewMgr")
    AppUser.RemovePush("push@taskChange", "MissionViewMgr")

    if MissionViewMgr.view_mission ~= nil then
        MissionViewMgr.view_mission:Over()  
        MissionViewMgr.view_mission = nil 
    end 

    if MissionViewMgr.view_rank ~= nil then
        MissionViewMgr.view_rank.view = nil
        MissionViewMgr.view_rank.Over()
        MissionViewMgr.view_rank = nil
    end

    MissionViewMgr.update_times    = 1
    MissionViewMgr.daily_dirty     = false
    MissionViewMgr.task_dirty      = false

    MissionViewMgr.DailyTask       = {}
    MissionViewMgr.DailyLive       = {}
    MissionViewMgr.TaskMain        = {}
    MissionViewMgr.TaskBranch      = {}
    MissionViewMgr.TaskAchievement = {}
end

function MissionViewMgr.OverUI()
    AppUser.RemoveUpdate("MissionViewMgr")
    AppUser.RemovePush("push@dailyLiveness", "MissionViewMgr")
    AppUser.RemovePush("push@taskRequestChange", "MissionViewMgr")
    AppUser.RemovePush("push@taskChange", "MissionViewMgr")
end

function MissionViewMgr.Update(delta)
    if (MissionViewMgr.update_times % 300) == 0 then
        -- 5秒刷新一次状态
        if MissionViewMgr.task_dirty == true then
            MissionViewMgr.RefreshMissionView()
        end
        if MissionViewMgr.daily_dirty == true then
            MissionViewMgr.RefreshMissionView()
        end
    end

    MissionViewMgr.update_times = MissionViewMgr.update_times + 1
end

-- 日常和任务的显示
function MissionViewMgr.ShowMissionView()
    MissionViewMgr.view_mission = require("src.app.mission.view.MissionView").new()
    MissionViewMgr.view_mission:Start()

    UITitle.SetTitle("MissionViewMgr", "mission_new.layout", 0 , "title_renwu")
end

function MissionViewMgr.RefreshMissionView()
    if MissionViewMgr.view_mission ~= nil then
        MissionViewMgr.view_mission:RefreshMissionView()
        MissionViewMgr.task_dirty = false
    end
end

function MissionViewMgr.SetActiveUI()
    if MissionViewMgr.view_mission ~= nil then
        MissionViewMgr.view_mission:SetActiveUI()
        MissionViewMgr.daily_dirty = false
    end
end

--攻城榜
function MissionViewMgr.InitRankDataMgr()
    PlayerRankMgr.ShowRankInOtherMgr(4, MissionViewMgr.view_mission)
    MissionViewMgr.view_rank = PlayerRankMgr
end

function MissionViewMgr.ShowRankView()
    if not MissionViewMgr.view_rank then
        MissionViewMgr.InitRankDataMgr()
    else
        PlayerRankMgr.dataMgr:ClearData()
        MissionViewMgr.view_rank.ShowRankByType(4)
    end

end

function MissionViewMgr.HaveCompleteDailyMission()
    for taskVid, taskInfo in pairs(MissionViewMgr.DailyTask) do
        --只有在进行中的任务才在面板显示
        if MissionState.Carring == taskInfo.state then
            if true == taskInfo.completed then
                return true
            end
        end
    end
    return false
end

function MissionViewMgr.HaveCompleteMainMission()
    for taskVid, taskInfo in pairs(MissionViewMgr.TaskMain) do
        if MissionState.Carring == taskInfo.state then
            if true == taskInfo.completed then
                return true
            end
        end
    end
    for taskVid, taskInfo in pairs(MissionViewMgr.TaskBranch) do
        if MissionState.Carring == taskInfo.state then
            if true == taskInfo.completed then
                return true
            end
        end
    end
    for taskVid, taskInfo in pairs(MissionViewMgr.TaskAchievement) do
        if MissionState.Carring == taskInfo.state then
            if true == taskInfo.completed then
                return true
            end
        end
    end
    return false
end

--推送 活跃度变化
function MissionViewMgr.DailyLivenessChange(_body)
    local data = _body.data
    if data.taskType ~= nil then
        MissionViewMgr.DailyLive = data.dailyLive
        MissionViewMgr.daily_dirty = true
    end
end

--推送 任务进度发生改变
function MissionViewMgr.TaskRequestChange(_body)
    local data = _body.data
    if data.taskType ~= nil then
        if     data.taskType == MissionViewType.Daily_Task then
            MissionViewMgr.DailyTask[tostring(data.taskVid)] = data
        elseif data.taskType == MissionViewType.Task_Main then
            MissionViewMgr.TaskMain[tostring(data.taskVid)] = data
        elseif data.taskType == MissionViewType.Task_Branch then
            MissionViewMgr.TaskBranch[tostring(data.taskVid)] = data
        elseif data.taskType == MissionViewType.Task_Achievement then
            MissionViewMgr.TaskAchievement[tostring(data.taskVid)] = data
        end

        MissionViewMgr.task_dirty = true
   end
end

--推送 有新任务或者任务的状态发生改变
function MissionViewMgr.TaskStateChange(_body)
    local data = _body.data
    if data.taskType ~= nil then
        if     data.taskType == MissionViewType.Daily_Task then
            MissionViewMgr.DailyTask[tostring(data.taskVid)] = data
        elseif data.taskType == MissionViewType.Task_Main then
            MissionViewMgr.TaskMain[tostring(data.taskVid)] = data
        elseif data.taskType == MissionViewType.Task_Branch then
            MissionViewMgr.TaskBranch[tostring(data.taskVid)] = data
        elseif data.taskType == MissionViewType.Task_Achievement then
            MissionViewMgr.TaskAchievement[tostring(data.taskVid)] = data
        end

        MissionViewMgr.task_dirty = true
   end
end

-- 获取某一类型的任务数据
function MissionViewMgr.GetMissionViewData(taskType)
    if     taskType == MissionViewType.Daily_Task then
        MissionViewMgr.DailyTask = {}
        MissionViewMgr.DailyLive = {}
        if true == UnLockMgr.GetUnLockState(UnLock.DailyTask) then
            MissionViewMgr.GetTaskList(taskType, MissionViewMgr.DailyTask)
        end
    elseif taskType == MissionViewType.Task_Main then
        MissionViewMgr.TaskMain = {}
        if true == UnLockMgr.GetUnLockState(UnLock.TASK) then
            MissionViewMgr.GetTaskList(taskType, MissionViewMgr.TaskMain)
        end
    elseif taskType == MissionViewType.Task_Branch then
        MissionViewMgr.TaskBranch = {}
        if true == UnLockMgr.GetUnLockState(UnLock.TASK) then
            MissionViewMgr.GetTaskList(taskType, MissionViewMgr.TaskBranch)
        end
    elseif taskType == MissionViewType.Task_Achievement then
        MissionViewMgr.TaskAchievement = {}
        if true == UnLockMgr.GetUnLockState(UnLock.TASK) then
            MissionViewMgr.GetTaskList(taskType, MissionViewMgr.TaskAchievement)
        end
    end
end

--网络数据
function MissionViewMgr.GetTaskList(taskType, taskList)
    local function InitTaskList(taskList, data)
        --按照如下的方式组织数据
        for _, task in ipairs(data) do
            taskList[tostring(task.taskVid)] = task
        end
    end
    
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            InitTaskList(taskList, recv_data.data.tasks)

            if taskType == MissionViewType.Daily_Task then
                MissionViewMgr.DailyLive = recv_data.data.dailyLive
            end
            --
            MissionViewMgr.RefreshMissionView()
            --
            if taskType == MissionViewType.Task_Achievement then
                GuideMgr.CheckShow()
            end
        else
            MessageInfo.ShowMsgError("获取任务信息失败！")
        end
    end

    local net_msg = {}
    net_msg["type"] = taskType
    Network.Send_A("task@getList", net_msg, Recv)
end

 --活跃度奖励领取
function MissionViewMgr.GetDailyTaskBoxReward(index, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --客户端本地修改一下数据
            MissionViewMgr.DailyLive.levels[index].state = MissionActiveState.GetReward
            Utils.ShowRewards(recv_data.data.rewardList, callback)
        else
            MessageInfo.ShowMsgError("领取活跃度奖励失败！")
        end
    end

    local net_msg = {}
    net_msg["id"] = MissionViewMgr.DailyLive.levels[index].id
    Network.Send_A("task@getDailyTaskBoxReward", net_msg, Recv)
end

function MissionViewMgr.CheckCommentRed()
    if MissionViewMgr.view_mission then
        MissionViewMgr.view_mission:CheckCommentRed()
    end
end

--引导:获取升品的接受按钮
function MissionViewMgr.GetNewPlayerGuideButton()
    if MissionViewMgr.view_mission then
        MissionViewMgr.view_mission.mission_daily_box:LockScroll()
        MissionViewMgr.view_mission.mission_main_box:LockScroll()
        return MissionViewMgr.view_mission.new_player_guide_button
    end
    return nil
end

--引导:移动到指定位置
function MissionViewMgr.ScrollToDes(type,vid)
    if MissionViewMgr.view_mission then
        MissionViewMgr.view_mission:ScrollToDes(type, vid)
    end
end


