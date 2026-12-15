# CTXD Battle Engine — Đặc tả dịch ngược

> Trạng thái: Tài liệu đặc tả đang được hoàn thiện, dựa trên mã Lua đã được bản địa hóa tiếng Việt và có thể đọc được, được commit trong repository này.
> Phạm vi: Điều phối và phát lại trận chiến ở phía client. Tài liệu này **không khẳng định đã khôi phục được các công thức chiến đấu có thẩm quyền ở phía server**.
> Rà soát lần cuối: 2026-12-15.
> Bản dịch: Tiếng Việt. Tên lớp, hàm, trường dữ liệu, hằng số, đường dẫn và đoạn mã được giữ nguyên để tiện đối chiếu source.

## 1. Quy ước về bằng chứng và mức độ tin cậy

- **ĐÃ XÁC NHẬN (CONFIRMED)**: Có thể quan sát trực tiếp trong phần triển khai Lua đã kiểm tra.
- **SUY LUẬN (INFERENCE)**: Kết luận được hỗ trợ bởi nhiều luồng xử lý phía client, nhưng chưa được chứng minh là phản ánh nội bộ server.
- **CHƯA RÕ (OPEN)**: Cần kiểm tra thêm source, thu thập dữ liệu runtime hoặc có dữ liệu server/replay.

Khi mở rộng tài liệu, hãy giữ nguyên các nhãn này. Không nâng một suy luận thành thông tin đã xác nhận nếu chưa có bằng chứng mới.

## 2. Tóm tắt điều hành

**ĐÃ XÁC NHẬN:** Client trận chiến thông thường nhận snapshot trận đấu cùng dữ liệu round/action đã được sắp thứ tự thông qua `BattleMgr`, chuyển tiếp dữ liệu đến `BattleScheduler`, tạo đối tượng round bằng `RoundFactory`, xây dựng cây action bằng `ActFactory`, sau đó phát các action thông qua những lớp action-player.

**ĐÃ XÁC NHẬN:** Một round đang chạy được điều khiển bởi mảng `roundCmd.actions` được cung cấp. Các action gốc được nhóm và khởi chạy theo thứ tự trong mảng. Action con cũng được nhóm theo độ sâu của cây/mối quan hệ cha-con; các action trong cùng một nhóm được khởi chạy đồng thời, còn nhóm tiếp theo phải chờ nhóm hiện tại hoàn tất.

**SUY LUẬN:** Trong các trận chiến mạng thông thường, client chủ yếu tiếp nhận sự kiện chiến đấu do server cung cấp để phát lại và trình bày trạng thái. Source đã kiểm tra đọc giá trị sát thương từ payload của action thay vì tự tính toàn bộ công thức chiến đấu tại client. Điều này không chứng minh mọi chế độ chiến đấu đều được tính ở server; các chế độ simulator có luồng xử lý riêng và cần được phân tích độc lập.

**CHƯA RÕ:** Chính sách xác định thứ tự lượt, quy tắc tốc độ/phá hòa, quy tắc bỏ lượt do hiệu ứng khống chế và các phép tính sát thương/buff có thẩm quyền chưa được xác lập từ những file đã kiểm tra. Không triển khai chuỗi cố định `A1 → B1 → A2 → B2` như thể đó là quy tắc CTXD đã được xác minh.

## 3. Luồng thực thi chính

```text
Phản hồi mạng / dữ liệu trận chiến
        |
        v
BattleMgr.PlayBattle / RecvRoundsData / RecvBattleEndData
        |
        v
BattleScheduler.HandleInitData / HandleRoundsListData / HandleEndData
        |
        v
RoundFactory.CreateRound
        |
        v
RoundBattleRunning.Init
        |  đọc roundCmd.actions
        v
ActFactory.CreateAct
        |  đọc đệ quy action.next
        v
Cây Act -> các ActGroup
        |
        v
BattleScheduler.PlayAct
        |
        v
ActPlayerFactory -> các lớp Player<Action>
        |
        v
Cập nhật hiển thị Troop / buff / UI / chiến trường
```

Các file source quan trọng:

- [BattleMgr.lua](../battle/BattleMgr.lua)
- [BattleScheduler.lua](../battle/scheduler/BattleScheduler.lua)
- [RoundFactory.lua](../battle/scheduler/round/RoundFactory.lua)
- [RoundBase.lua](../battle/scheduler/round/RoundBase.lua)
- [RoundBattleRunning.lua](../battle/scheduler/round/RoundBattleRunning.lua)
- [ActFactory.lua](../battle/scheduler/action/ActFactory.lua)
- [ActBase.lua](../battle/scheduler/action/ActBase.lua)
- [ActGroup.lua](../battle/scheduler/ActGroup.lua)
- [PlayerBase.lua](../battle/actionPlayer/PlayerBase.lua)
- [ActPlayerFactory.lua](../battle/actionPlayer/ActPlayerFactory.lua)

## 4. BattleMgr: tiếp nhận dữ liệu mạng và gửi yêu cầu

### 4.1. Dữ liệu đầu vào

**ĐÃ XÁC NHẬN:** `BattleMgr.PlayBattle(data)` chuyển `battleSnap` đến `BattleScheduler.HandleInitData`, sau đó khởi chạy scheduler nếu có snapshot trận chiến. Hàm này cũng chuyển tiếp metadata macro/story và áp dụng các thiết lập tự động/tốc độ.

**ĐÃ XÁC NHẬN:** `BattleMgr.RecvRoundsData(data)` chuyển `data.battleRoundList` đến `BattleScheduler.HandleRoundsListData` sau khi kiểm tra battle ID. Với một trận macro chưa có đối tượng battle được khởi tạo, hàm xử lý riêng phần tử `BATTLE_NEXT` đầu tiên.

**ĐÃ XÁC NHẬN:** `BattleMgr.RecvBattleEndData(data)` chuyển payload kết thúc trận đến `BattleScheduler.HandleEndData`.

**ĐÃ XÁC NHẬN:** Dữ liệu mô phỏng có các hàm tiếp nhận riêng: `RecvBattleSimData` và `RecvBattleSimAdvData`; cả hai đều được định tuyến đến `BattleSimMgr`.

### 4.2. Yêu cầu sử dụng tuyệt kỹ

**ĐÃ XÁC NHẬN:** `BattleMgr.CastUltimateSkill(loc, targets, callback)` chuyển vị trí quân thành ID rút gọn, gửi yêu cầu `skill@cast` (hoặc tiền tố riêng theo chế độ chiến đấu) cùng các trường `battleId`, `castUnitId` và `targetIds`, rồi chờ phản hồi mạng thành công trước khi cập nhật phần hiển thị trạng thái thi triển của quân ở client.

**SUY LUẬN:** Yêu cầu từ client đề nghị dịch vụ battle thực hiện tuyệt kỹ; phương thức đã kiểm tra không tự giải quyết kết quả chiến đấu của tuyệt kỹ.

Nguồn: [BattleMgr.lua](../battle/BattleMgr.lua), đặc biệt là `PlayBattle`, `RecvRoundsData`, `RecvBattleEndData` và `CastUltimateSkill`.

## 5. BattleScheduler: thứ tự thông điệp và hàng đợi round

### 5.1. Chuỗi push/thông điệp

**ĐÃ XÁC NHẬN:** `BattleScheduler` duy trì biến `pushIdxCur`. Với các loại battle không phải `Sim`, `CheckPushMessageIdxAndHandleData_` yêu cầu có `data.id` và chỉ chấp nhận thông điệp khi:

```lua
BattleScheduler.pushIdxCur + 1 == data.id
```

Khi chấp nhận, hàm tăng `pushIdxCur` rồi gọi handler được truyền vào. Các ID đến sai thứ tự hoặc bị trùng sẽ bị loại bỏ theo luồng xử lý này.

**ĐÃ XÁC NHẬN:** `HandleRoundsListData` duyệt danh sách nhận được và chuyển từng round qua cùng cơ chế kiểm tra chỉ số thông điệp. `HandleEndData` cũng dùng cơ chế đó trước khi xử lý sự kiện kết thúc.

**ĐÃ XÁC NHẬN:** Dữ liệu round được chấp nhận sẽ chuyển thành đối tượng bằng `RoundFactory.CreateRound(data, #rounds + 1)` rồi thêm vào `BattleScheduler.rounds`, ngoại trừ trường hợp đặc biệt của file replay đối với các round chiếm đóng có thời gian hồi chiêu.

### 5.2. Tiến trình round

**ĐÃ XÁC NHẬN:** Scheduler khởi chạy round tiếp theo trong hàng đợi nếu có; nếu không, nó chuyển sang trạng thái chờ dữ liệu bổ sung từ server. `OnRoundFinished(roundIdx)` kiểm tra chỉ số round vừa hoàn tất có khớp chỉ số hiện tại hay không. Round `BATTLE_END` sẽ xóa đối tượng battle đang hoạt động; các round khác đưa scheduler trở lại trạng thái chờ.

**ĐÃ XÁC NHẬN:** `StartNextRound_` tăng chỉ số round hiện tại rồi gọi `round:Start()`.

### 5.3. Ý nghĩa và giới hạn

- **ĐÃ XÁC NHẬN:** ID thông điệp quy định thứ tự các sự kiện battle đi vào client.
- **ĐÃ XÁC NHẬN:** Scheduler sắp thứ tự các đối tượng round.
- **CHƯA RÕ:** ID thông điệp không phải bằng chứng về thứ tự lượt của tướng. Chúng sắp thứ tự thông điệp do server push, không nhất thiết thể hiện thứ tự hành động/initiative của từng tướng.
- **CHƯA RÕ:** Cần kiểm tra snapshot trận chiến và payload `roundCmd` được ghi nhận để xác định đầy đủ ý nghĩa round/section/side ở server.

Nguồn: [BattleScheduler.lua](../battle/scheduler/BattleScheduler.lua).

## 6. Khởi tạo round và lập lịch action

### 6.1. Các loại round

**ĐÃ XÁC NHẬN:** `RoundFactory.CreateRound` chọn lớp round dựa trên `data.type`. Hàm xử lý các loại round bắt đầu trận, đang chạy, round tiếp theo, bắt đầu/chuyển section, kết thúc trận và một số loại đặc biệt khác. Một sự kiện `BATTLE_NEXT` có `battleInfo.side == BOTH` được ánh xạ thành round bắt đầu trận; các side khác được ánh xạ thành round chuyển tiếp.

**CHƯA RÕ:** Ý nghĩa đầy đủ của mọi loại round cần được kiểm tra riêng qua toàn bộ factory và tất cả lớp round.

Nguồn: [RoundFactory.lua](../battle/scheduler/round/RoundFactory.lua).

### 6.2. Payload của round đang chạy

**ĐÃ XÁC NHẬN:** `RoundBattleRunning:Init` đọc các trường:

- `roundCmd.battleId`
- `roundCmd.round`
- `roundCmd.side`
- `roundCmd.actions`

Hàm duyệt `actions` bằng `ipairs`, tạo một action gốc cho mỗi phần tử và lưu chúng trong `actTrees`.

### 6.3. Cây action và cơ chế nhóm

**ĐÃ XÁC NHẬN:** `ActBase:InitChildren_` tạo đệ quy các action con từ `data.next`.

**ĐÃ XÁC NHẬN:** `RoundBattleRunning` tạo:
1. Một nhóm gốc cho mỗi action gốc.
2. Một nhóm con chứa các action con trực tiếp của từng action cha.
3. Tiếp tục đệ quy để tạo các nhóm ở từng cấp hậu duệ.

Các nhóm gốc được thêm theo thứ tự duyệt danh sách action gốc. `RoundBase:StartNextActGroup_` khởi chạy nhóm đầu tiên chưa bắt đầu và không chuyển tiếp khi nhóm hiện tại hoặc một action điều khiển round vẫn đang hoạt động.

**ĐÃ XÁC NHẬN:** `ActGroup:Start` gọi `BattleScheduler.PlayAct` cho từng action chưa bắt đầu trong nhóm. Vì vậy, các action trong cùng nhóm được khởi chạy đồng thời; nhóm chỉ hoàn tất sau khi mọi action trong nhóm đã hoàn tất.

**Diễn giải quan trọng:** Các action gốc được tuần tự hóa theo từng nhóm; các action anh em ở cùng cấp con dưới một action cha được khởi chạy đồng thời khi nhóm bắt đầu. Cấu trúc phát lại phía client là cây action, không phải vòng lặp luân phiên hai phe được hard-code.

Nguồn: [RoundBattleRunning.lua](../battle/scheduler/round/RoundBattleRunning.lua), [RoundBase.lua](../battle/scheduler/round/RoundBase.lua), [ActBase.lua](../battle/scheduler/action/ActBase.lua), [ActGroup.lua](../battle/scheduler/ActGroup.lua).

## 7. Mô hình action và các trường payload

### 7.1. Các trường action dùng chung

**ĐÃ XÁC NHẬN:** `ActBase` đọc ID quân nguồn và đích dạng rút gọn (`srcId`, `destId`), ánh xạ chúng sang vị trí quân ở client và đọc đệ quy các action con trong `next`.

**ĐÃ XÁC NHẬN:** Một action có các cờ vòng đời (`started`, `finished`, `childrenFinished`), con trỏ đến action cha, danh sách action con, chỉ số nhóm/round, các action liên quan và một player tương ứng trong khi chạy.

### 7.2. Action kỹ năng

**ĐÃ XÁC NHẬN:** `ActSkill` đọc `skillType`, `skillId`, `name`, `pic`, `destId` và `target` tùy chọn. Hàm chuẩn hóa một số ID kỹ năng NPC, tuyệt kỹ và chiến xa. Hàm phân loại cách chọn mục tiêu từ chuỗi target thành các nhóm như đơn mục tiêu, một hàng, toàn bộ, ngẫu nhiên và bản thân.

**CHƯA RÕ:** Đây là phân loại phía client phục vụ hiển thị/chọn mục tiêu. Thuật toán xác định mục tiêu thực tế và quy tắc ưu tiên/chuyển mục tiêu vẫn cần kiểm tra dữ liệu hiệu ứng kỹ năng, helper và dữ liệu runtime.

Nguồn: [ActSkill.lua](../battle/scheduler/action/ActSkill.lua).

### 7.3. Action gây sát thương / hồi phục

**ĐÃ XÁC NHẬN:** `ActFactory` ánh xạ payload `HURT` có `hp >= 0` thành `ActHurt`; payload có `hp` âm được ánh xạ thành `ActRecover`.

**ĐÃ XÁC NHẬN:** `ActHurt` đọc:
- `hp`: giá trị sát thương được lớp phát lại sử dụng.
- `crit`: dấu hiệu đòn chí mạng.
- `extraHp`: sát thương bổ sung.
- `reduceHp`: lượng sát thương bị giảm.
- `equipEffect`: danh sách ID hiệu ứng trang bị.

**ĐÃ XÁC NHẬN:** `GenerateMulitDamage` phân bổ tổng sát thương và giảm trừ được cung cấp thành nhiều lần hiển thị đòn đánh. Hàm có thể dùng ngẫu nhiên để thay đổi lượng sát thương hiển thị ở từng hit nhưng vẫn giữ nguyên tổng. Hàm cũng đặt vị trí hit chí mạng theo `multiHitCritAt`.

**SUY LUẬN:** Những trường này là dữ liệu kết quả được client tiêu thụ, không đủ để tái tạo công thức sát thương có thẩm quyền. Không sử dụng `GenerateMulitDamage` làm công thức sát thương cơ sở của game.

Nguồn: [ActFactory.lua](../battle/scheduler/action/ActFactory.lua), [ActHurt.lua](../battle/scheduler/action/ActHurt.lua).

### 7.4. Action buff

**ĐÃ XÁC NHẬN:** `ActAddBuff` đọc `buffId` và `uId`, sau đó tạo đối tượng buff từ payload của action.

**CHƯA RÕ:** Thời hạn buff, chính sách cộng dồn, thời điểm kích hoạt, thứ tự ưu tiên tẩy hiệu ứng/miễn nhiễm và các chỉ số bị thay đổi cần được truy vết qua `data/Buff.lua`, `data/BattleBuff.lua`, `data/BuffCmd.lua`, `buffCmdPlayer`, `BuffEffectTable.lua` và `SkillEffectTable.lua`.

Nguồn: [ActAddBuff.lua](../battle/scheduler/action/ActAddBuff.lua).

## 8. Action player và cơ chế thời gian

**ĐÃ XÁC NHẬN:** `BattleScheduler.PlayAct` lấy player từ `ActPlayerFactory.CreateActPlayer(act)`, khởi tạo player rồi gọi `player:Run(act, ...)`.

**ĐÃ XÁC NHẬN:** `PlayerBase:Run` gắn action với player, gọi `act:Start`, sau đó chạy phần triển khai của player. `FinishAct_` kết thúc action và giải phóng mọi khóa điều khiển round mà player đã đăng ký.

**ĐÃ XÁC NHẬN:** Player có thể gọi `ControlRoundWithAct_` để đăng ký action của nó làm action điều khiển trên round. Khi vẫn còn action điều khiển, round sẽ không bắt đầu nhóm action tiếp theo.

**ĐÃ XÁC NHẬN:** `PlayerMultiHitSupported` đọc số hit liên tiếp, độ trễ giữa từng hit và cờ `controlMultiHitByPlayer` tùy chọn từ `skillInfo` của player cha. Nó thực thi số callback hit đã cấu hình, trừ khi việc multi-hit được điều khiển bởi player khác.

**SUY LUẬN:** Đây là cơ chế đồng bộ phát lại. Nó không chứng minh rằng tướng bị khống chế/choáng sẽ bị bỏ lượt trong phép tính thứ tự lượt ở server.

Nguồn: [PlayerBase.lua](../battle/actionPlayer/PlayerBase.lua), [PlayerMultiHitSupported.lua](../battle/actionPlayer/PlayerMultiHitSupported.lua).

## 9. Luồng simulation là một nhánh riêng

**ĐÃ XÁC NHẬN:** `BattleMgr` định tuyến `RecvBattleSimData` và `RecvBattleSimAdvData` đến `BattleSimMgr`. Vì vậy, cần nghiên cứu riêng luồng round/action thông thường và luồng simulation.

**CHƯA RÕ:** Cần kiểm tra `simulator/BattleSimMgr.lua`, `BattleSimView.lua` và các lớp dữ liệu/cấu hình riêng của simulation trước khi kết luận simulation tính kết quả ở client hay chỉ hiển thị kết quả từ server.

## 10. Các kết luận hiện đã xác minh

| Chủ đề | Kết quả hiện tại | Trạng thái |
|---|---|---|
| Tiếp nhận battle thông thường | BattleMgr chuyển snapshot/round/dữ liệu kết thúc đến scheduler | ĐÃ XÁC NHẬN |
| Chuỗi push | Luồng không phải Sim chỉ chấp nhận ID thông điệp kế tiếp liên tục | ĐÃ XÁC NHẬN |
| Nguồn round | Round đang chạy đọc `roundCmd.actions` | ĐÃ XÁC NHẬN |
| Thứ tự action gốc | Các nhóm gốc được lập lịch theo thứ tự mảng action gốc | ĐÃ XÁC NHẬN |
| Action con cùng cấp | Các action trong cùng nhóm được khởi chạy đồng thời | ĐÃ XÁC NHẬN |
| Action lồng nhau | Được tạo đệ quy từ `next` | ĐÃ XÁC NHẬN |
| Giá trị sát thương | `hp` được dùng như giá trị kết quả action | ĐÃ XÁC NHẬN |
| Công thức sát thương cơ sở | Chưa tìm thấy trong các lớp phát lại đã kiểm tra | CHƯA RÕ |
| Initiative/thứ tự tốc độ tướng | Chưa xác lập | CHƯA RÕ |
| Chính sách bỏ lượt do khống chế | Chưa xác lập | CHƯA RÕ |
| Quy tắc thời hạn/cộng dồn/kích hoạt buff | Chưa truy vết từ đầu đến cuối | CHƯA RÕ |
| Yêu cầu tuyệt kỹ | Gửi đến server qua `skill@cast` (có tiền tố riêng theo chế độ) | ĐÃ XÁC NHẬN |
| Simulation cục bộ | Có luồng `BattleSimMgr` riêng | ĐÃ XÁC NHẬN; nội bộ CHƯA RÕ |

## 11. Các file source cần kiểm tra tiếp theo

Ưu tiên những file đã có trong cây source Lua bản địa hóa:

1. **Simulation và trạng thái battle**
   - `battle/simulator/BattleSimMgr.lua`
   - `battle/simulator/BattleSimView.lua`
   - `battle/data/Battle.lua`
   - `battle/data/Troop.lua`

2. **Vòng đời buff và điều khiển trạng thái**
   - `battle/data/Buff.lua`
   - `battle/data/BattleBuff.lua`
   - `battle/data/BuffCmd.lua`
   - `battle/buffCmdPlayer/BuffCmdAbstractPlayer.lua`
   - `battle/config/BuffEffectTable.lua`

3. **Định nghĩa kỹ năng và ngữ nghĩa hiệu ứng**
   - `battle/config/SkillEffectTable.lua`
   - `battle/BattleHelper.lua`
   - `battle/BattleConstants.lua`
   - `battle/config/BattleConfig.lua`
   - `battle/config/HeroConfig.lua` (cần xác minh đường dẫn thực tế trong repository trước khi sử dụng)

4. **Ngữ nghĩa action**
   - `battle/scheduler/action/ActDodge.lua`
   - `battle/scheduler/action/ActRecover.lua`
   - `battle/scheduler/action/ActRemoveBuff.lua`
   - `battle/scheduler/action/ActDie.lua`
   - `battle/actionPlayer/PlayerHurt.lua`
   - `battle/actionPlayer/PlayerAddBuff.lua`
   - `battle/actionPlayer/PlayerRemoveBuff.lua`

5. **Bằng chứng runtime**
   - Thu thập payload `battleRoundList` / `roundCmd.actions` đại diện từ một bài kiểm tra/replay cục bộ được phép.
   - So sánh ít nhất một đòn đánh thường, một tuyệt kỹ, một kỹ năng đa mục tiêu, một hiệu ứng khống chế, một lần hồi sinh và một chuỗi kết thúc trận.

## 12. Quy tắc triển khai engine webgame

Cho đến khi có bằng chứng mạnh hơn:

1. Mô hình hóa kết quả từ server/sự kiện thành một cây action có thứ tự, không phải vòng lặp luân phiên cố định giữa phe A và phe B.
2. Phân biệt chuỗi action gốc với các action anh em chạy song song.
3. Tách biệt phần giải quyết kết quả chiến đấu có thẩm quyền với phần phát lại/trình bày.
4. Khi phát lại battle log tương thích với source, coi các giá trị sát thương/trạng thái được cung cấp là kết quả đã được giải quyết.
5. Đặt các công thức (initiative, chính xác, chí mạng, phòng thủ, sát thương, thời hạn buff) trong các module độc lập để có thể thay thế khi được xác minh.
6. Giữ nhãn bằng chứng và tham chiếu source cho mọi quy tắc được nhập vào.
7. Không hard-code quy tắc choáng/bỏ lượt chưa được xác minh chỉ dựa trên cơ chế điều khiển phát lại của client.

## 13. Nhật ký thay đổi

- 2026-12-15: Tạo đặc tả ban đầu từ việc kiểm tra BattleMgr, BattleScheduler, RoundFactory, RoundBase, RoundBattleRunning, ActFactory, ActBase, ActGroup, ActSkill, ActHurt, PlayerBase và PlayerMultiHitSupported.

## 14. Phân tích bổ sung: bộ kiểm thử simulation, trạng thái battle, lưới đội hình và buff

### 14.1. Simulation manager là bộ điều khiển chế độ kiểm thử, không phải engine công thức chiến đấu cục bộ

**ĐÃ XÁC NHẬN:** `BattleSimMgr` định nghĩa ba chế độ UI/kiểm thử: `NONE`, `WHEEL` và `SOLO`. Các phương thức `StartWheel` và `StartSolo` gửi yêu cầu kiểm thử (`test@tickBattle` hoặc `test@battle`) và cập nhật bộ đếm hàng đợi/thắng dựa trên phản hồi server. `RunAdv` gửi tham số đến `test@smallMoniBattle` (tư chất, cấp đột phá, thức tỉnh, ID/cấp bảo vật, số lần thất bại và số nhóm).

**ĐÃ XÁC NHẬN:** `WatchBattle` ủy quyền phát lại cho `BattleMgr.WatchBattle(..., BattleType.Sim)` khi có battle ID, hoặc cho `BattleMgr.PlayerReplayFile` khi có file replay.

**SUY LUẬN:** `BattleSimMgr.lua` đã kiểm tra là lớp điều phối kiểm thử/UI và bản thân nó không triển khai thuật toán giải quyết kết quả chiến đấu. Điều này thu hẹp phạm vi cần tìm nhưng chưa giải quyết hoàn toàn câu hỏi kết quả simulation được tính ở đâu: các endpoint kiểm thử phía server và những module simulator khác vẫn chưa được kiểm tra.

Nguồn: [BattleSimMgr.lua](../battle/simulator/BattleSimMgr.lua).

### 14.2. Snapshot battle và cấu trúc dữ liệu troop

**ĐÃ XÁC NHẬN:** `Battle:Init` tạo bản ghi hai phe tấn công và phòng thủ từ snapshot battle. Các trường cấp phe gồm tên, HP tối đa, định danh lực lượng/người chơi, army ID, cấp người chơi, lực chiến, ảnh đại diện, tên đội trưởng, cờ trùng army, số lượng tiêu diệt và khung đại diện.

**ĐÃ XÁC NHẬN:** Danh sách troop của mỗi phe được tạo từ các phần tử `attacker` / `defender` bằng `Troop:InitWithTroopData`; chiến xa tùy chọn được khởi tạo riêng. Mỗi phe cũng nhận danh sách buff troop áp dụng toàn trận từ `attTroopBuffList` / `defTroopBuffList`.

**ĐÃ XÁC NHẬN:** Payload troop thông thường được sử dụng cho các trường gồm vị trí, phe/cờ attacker, ID, tên tướng/ID tướng/ảnh đại diện/giới tính, tư chất, sao, phẩm chất, thức tỉnh, tên/ID/animation binh chủng, cấp, HP/HP tối đa, SP/SP tối đa, loại/giá trị địa hình, buff ban đầu, metadata ID/loại/mục tiêu kỹ năng, cờ boss/helper/NPC, cờ hiển thị và số lượng tiêu diệt.

**ĐÃ XÁC NHẬN:** Khi khởi tạo kỹ năng, một số ID kỹ năng NPC được chuẩn hóa (ID từ 1.000.000 trở lên được chia cho 1.000), tra cứu `first_intro` trong `BattleMgr.SkillsConfig`, rồi chuyển ID kỹ năng qua `BattleHelper.ConvertSkill`. Quân tài nguyên được gán kỹ năng quân tài nguyên thông thường; các troop khác được gán loại kỹ năng tuyệt kỹ.

**ĐÃ XÁC NHẬN:** Trạng thái buff của troop được lưu theo ID buff duy nhất (`uId`). `AddBuff` từ chối buff có ID đã tồn tại trong lịch sử `buffsRemoved` của troop; `RemoveBuff` xóa mục đang hoạt động, xóa vị trí chủ sở hữu và ghi ID đó vào lịch sử. `RemoveAllBuffs` ghi lại toàn bộ ID đang hoạt động trước khi xóa bản đồ buff.

Nguồn: [Battle.lua](../battle/data/Battle.lua), [Troop.lua](../battle/data/Troop.lua).

### 14.3. Hệ tọa độ đội hình

**ĐÃ XÁC NHẬN:** `BattleConfig` định nghĩa lưới đội hình tiêu chuẩn 5 hàng × 5 cột cho mỗi phe (`ROW_COUNT = 5`, `COLUMN_COUNT = 5`), vị trí phe phòng thủ được cộng độ lệch 25. Cấu hình cũng định nghĩa vị trí rút gọn 3 × 3 cho mỗi phe, với ID vị trí rút gọn của phe phòng thủ được cộng độ lệch 9.

**ĐÃ XÁC NHẬN:** `ConverMiniLoc2Loc` chuyển ID vị trí rút gọn sang hệ tọa độ tiêu chuẩn 5 cột đồng thời giữ nguyên phe. `GetSide`, `GetRow` và `GetColumn` suy ra phe và tọa độ lưới từ ID vị trí tiêu chuẩn.

**ĐÃ XÁC NHẬN:** `ROW_FIGHTING_MINI = 2` được `IsFighting` sử dụng để xác định hai hàng đầu là hàng giao chiến trong mô hình tọa độ này.

**Lưu ý triển khai:** Trong webgame, hãy giữ riêng ID vị trí đầu vào dạng rút gọn và vị trí battle chuẩn 5×5. Không giả định payload 3×3 có nghĩa toàn bộ trận chiến chỉ có chín ô mỗi phe.

Nguồn: [BattleConfig.lua](../battle/config/BattleConfig.lua).

### 14.4. Biểu diễn buff và các nhóm command

**ĐÃ XÁC NHẬN:** `Buff:Init` đọc `buffId`, ID duy nhất `uId`, tổng số round (`round`) và số round hiện tại (`curRound`). Hàm tạo danh sách buff command từ ba nhóm payload:
- `status`: các token trạng thái phân tách bằng dấu chấm phẩy.
- `attr`: các hiệu chỉnh thuộc tính phân tách bằng dấu chấm phẩy.
- `linkIds`: vị trí mục tiêu được liên kết, kết hợp với `linkType`.

**ĐÃ XÁC NHẬN:** `BuffCmd` biểu diễn mỗi command dưới một trong ba loại `STATUS`, `ATTR` hoặc `LINKING`. Payload thuộc tính được phân tích thành tên thuộc tính, chiều tăng/giảm và giá trị; các giá trị dạng phần trăm được chuyển đổi từ biểu diễn số được cung cấp. Tiền tố đặc biệt `stl` được phân tích thành command đánh cắp thuộc tính.

**ĐÃ XÁC NHẬN:** Một số token trạng thái mang tham số, gồm cấp độ cho một số loại khiên/trạng thái tiến hóa và SP cho trạng thái phong ấn. Client theo dõi trạng thái có thể thay đổi đối với một số trạng thái được chọn (ví dụ trạng thái vỡ/số lượt của khiên và SP/trạng thái vỡ của phong ấn).

**ĐÃ XÁC NHẬN:** `BuffCmd:AbsorbDamage` chứa các kiểm tra hấp thụ sát thương ở client cho khiên lửa, nước, đất, kim và ma pháp. Khiên nước hấp thụ sát thương tuyệt kỹ; khiên đất hấp thụ sát thương không phải tuyệt kỹ; khiên kim/ma pháp tiêu hao một cấp ở hit đầu tiên của chuỗi multi-hit nếu vẫn còn cấp. Khiên lửa hấp thụ sát thương trong khi trạng thái của nó được xử lý như một buff có thể bị phá.

**ĐÃ XÁC NHẬN:** `BuffCmd:ResistDamageForOther` xử lý số lượt khiên bạch hổ, phong ấn và trạng thái kiếm nam/nữ. Khiên bạch hổ tiêu hao một cấp ở hit đầu tiên; phong ấn và trạng thái kiếm được đánh dấu đã vỡ ở hit đầu tiên.

**ĐÃ XÁC NHẬN:** `BuffCmd:Break` đánh dấu khiên lửa và khiên ma pháp đã vỡ. `ChangeSP` thay đổi SP nội bộ của trạng thái phong ấn.

**Giới hạn quan trọng:** Các phương thức này xác lập cách client quản lý trạng thái và các hook hiển thị. Chúng không chứng minh đầy đủ thứ tự ưu tiên tính sát thương ở server, thứ tự cộng dồn khiên hoặc toàn bộ quy tắc miễn nhiễm/tẩy hiệu ứng.

Nguồn: [Buff.lua](../battle/data/Buff.lua), [BuffCmd.lua](../battle/data/BuffCmd.lua).

### 14.5. Player của buff command và sự liên kết với action

**ĐÃ XÁC NHẬN:** `BuffCmdPlayerFactory.CreatePlayer` chọn lớp player/hiển thị chuyên biệt dựa trên loại command và trạng thái. Factory có player riêng cho một số loại khiên, phong ấn, tiến hóa, kiếm, khiêu khích, khát máu, biến mất và một số hiệu ứng liên kết; các trạng thái khác dùng player trạng thái/liên kết tổng quát. Command thuộc tính sử dụng player thuộc tính.

**ĐÃ XÁC NHẬN:** `BuffCmdAbstractPlayer` tải metadata hiển thị từ `BuffEffectTable.buff`, được tra cứu theo trạng thái, thuộc tính hoặc loại liên kết và có thể chuyên biệt hóa thêm theo buff ID. Nó tải trước các hiệu ứng đã cấu hình, gắn hiệu ứng vào lớp hiển thị troop/tướng, quản lý listener và giải phóng hiệu ứng khi phần trình bày buff kết thúc.

**ĐÃ XÁC NHẬN:** `PlayerAddBuff` thêm buff vào thực thể troop, khởi chạy các player buff-command tương ứng và phối hợp với action con liên quan:
- Thuộc tính tăng HP có thể kích hoạt action con `RECOVER` tương ứng.
- Thuộc tính giảm HP có thể kích hoạt action con `HURT` tương ứng.
- Thuộc tính tăng/giảm SP có thể kích hoạt action con SP hoặc trạng thái sẵn sàng/kết thúc tuyệt kỹ tương ứng.
- Choáng, câm lặng hoặc hỗn loạn được áp dụng khi troop đang thi triển có thể ngắt phần hiển thị thi triển tuyệt kỹ.
- Choáng, câm lặng, hỗn loạn hoặc biến mất có thể kích hoạt action con kết thúc tuyệt kỹ.
- Trạng thái thiêu đốt/chảy máu có thể kích hoạt action gây sát thương tương ứng.
- Trạng thái dịch chuyển vị trí và tiến hóa có thể kích hoạt các loại action con tương ứng.

**ĐÃ XÁC NHẬN:** `PlayerRemoveBuff` xóa buff và xử lý các action con liên quan. Phá một buff có thể phá sẽ kích hoạt action con gây sát thương/né tránh/lẩn tránh bằng metadata thời gian/hiệu ứng hit; việc xóa trạng thái dịch chuyển vị trí và tiến hóa cũng có thể kích hoạt action con liên quan.

**ĐÃ XÁC NHẬN:** `PlayerRecover` chỉ áp dụng lượng hồi phục nếu troop chưa chết, trừ khi action được đánh dấu rõ ràng là hồi sinh. `PlayerDie` tránh áp dụng trạng thái chết lần nữa nếu troop đã chết và có thể phát action con SP của kẻ kết liễu.

**Diễn giải:** Luồng action của trận chiến không chỉ chứa các đòn đánh hiển thị mà còn có những action chuyển trạng thái được lồng bên dưới việc thêm/xóa buff. Engine phát lại trung thực phải giữ lại các action con này cùng thứ tự cha-con, thay vì tự suy ra toàn bộ hiệu ứng phụ chỉ từ tên buff.

Nguồn: [BuffCmdPlayerFactory.lua](../battle/buffCmdPlayer/BuffCmdPlayerFactory.lua), [BuffCmdAbstractPlayer.lua](../battle/buffCmdPlayer/BuffCmdAbstractPlayer.lua), [PlayerAddBuff.lua](../battle/actionPlayer/PlayerAddBuff.lua), [PlayerRemoveBuff.lua](../battle/actionPlayer/PlayerRemoveBuff.lua), [PlayerRecover.lua](../battle/actionPlayer/PlayerRecover.lua), [PlayerDie.lua](../battle/actionPlayer/PlayerDie.lua).

### 14.6. Ngữ nghĩa action bổ sung

**ĐÃ XÁC NHẬN:** `ActRecover` diễn giải payload `hp` âm thành lượng hồi phục dương (`recover = -hp`). Điều này nhất quán với việc factory ánh xạ payload `HURT` có HP âm thành action hồi phục.

**ĐÃ XÁC NHẬN:** `ActDodge` là action có kiểu riêng, được `PlayerDodge` tiêu thụ. Player này sử dụng lớp player hỗ trợ multi-hit và ủy quyền từng sự kiện né tránh cho thực thể troop mục tiêu.

**ĐÃ XÁC NHẬN:** `ActRemoveBuff` mang cả `buffId` và `uId`; luồng xóa ở runtime sử dụng `uId` để tìm và xóa chính xác instance buff đang hoạt động.

Nguồn: [ActRecover.lua](../battle/scheduler/action/ActRecover.lua), [ActDodge.lua](../battle/scheduler/action/ActDodge.lua), [ActRemoveBuff.lua](../battle/scheduler/action/ActRemoveBuff.lua), [PlayerDodge.lua](../battle/actionPlayer/PlayerDodge.lua).

## 15. Các kết luận đã xác minh — bản cập nhật

| Chủ đề | Kết quả cập nhật | Trạng thái |
|---|---|---|
| Simulation manager | Điều phối kiểm thử/UI; gửi yêu cầu kiểm thử và ủy quyền xem trận chiến | ĐÃ XÁC NHẬN |
| Công thức chiến đấu simulation | Không có trong BattleSimMgr đã kiểm tra; server/module simulator khác vẫn chưa rõ | CHƯA RÕ |
| Snapshot battle | Tạo bản ghi attacker/defender, danh sách troop, chiến xa và buff cấp phe | ĐÃ XÁC NHẬN |
| Payload troop | Mang metadata tướng, binh chủng, HP/SP, địa hình, kỹ năng, buff và hiển thị | ĐÃ XÁC NHẬN |
| Đội hình | Lưới chuẩn 5×5 mỗi phe; ID rút gọn 3×3 được ánh xạ sang vị trí chuẩn | ĐÃ XÁC NHẬN |
| Buff command | Có nhóm status, attribute và linking | ĐÃ XÁC NHẬN |
| Hấp thụ sát thương bằng buff | Một số kiểm tra khiên/trạng thái được triển khai ở client | ĐÃ XÁC NHẬN về logic client; ưu tiên ở server CHƯA RÕ |
| Action do buff kích hoạt | Player thêm/xóa buff phối hợp các action con hurt/recover/SP/ultimate/shift | ĐÃ XÁC NHẬN |
| Nguồn cấu hình tướng | Nằm ngoài nhánh battle, trong common/config; chưa được commit vào repository này tại thời điểm ghi nhận | CHƯA RÕ |

## 16. Các file và câu hỏi cần phân tích tiếp

1. Kiểm tra `BattleSimView.lua` để mô tả UI kiểm thử, bộ đếm dữ liệu, hành vi hàng đợi và các endpoint server khác nếu có.
2. Tìm và commit cấu hình dùng chung từ `app/common/config/HeroConfig.lua`, đồng thời xác định biến thể `ConfigData_hero.lua` mà client bản địa hóa thực sự tải (`CN` hay `NHK`). Không sao chép cả hai bộ dữ liệu lớn trước khi xác định đường dẫn/chế độ lựa chọn của loader.
3. Truy vết có chọn lọc `BuffEffectTable.lua` theo status/buff ID, không sao chép toàn bộ danh mục hiệu ứng hình ảnh vào quy tắc chiến đấu.
4. Kiểm tra các player buff chuyên biệt còn lại để xác định hành vi chính xác của khiên, phong ấn, khiêu khích, tiến hóa và liên kết.
5. Kiểm tra snapshot battle/replay có thẩm quyền để tìm ví dụ về thêm/xóa buff, hấp thụ khiên, hồi sinh, né tránh và cây action multi-hit.

## 17. Lựa chọn nhánh cấu hình của APK bản địa hóa

### 17.1. Bằng chứng thu thập từ gói APK tiếng Việt

**ĐÃ XÁC NHẬN:** Manifest APK bản địa hóa đã giải mã nằm tại `C:\\CTXD_ANALYSIS\\decoded_manifest\\AndroidManifest.xml`. Metadata ứng dụng có `android.app.lib_name = QQSG` và các entry AndroidX startup, nhưng không có metadata `build_channel`.

**ĐÃ XÁC NHẬN:** File Lua `constant_config.lua` của bản địa hóa đặt giá trị mặc định được đóng gói:

```lua
ConstantConfig.buildChannel = "701"
```

**ĐÃ XÁC NHẬN:** `ClientLocalData.Init()` gọi `org/cocos2dx/lua/AppActivity.getManifestValue("build_channel", callback)`. Callback Lua chỉ ghi đè `ConstantConfig.buildChannel` khi chuỗi trả về có độ dài lớn hơn 0 và không phải `"null"`.

**ĐÃ XÁC NHẬN:** `ProductLine.lua` chỉ gán `ProductLine.UseNation = "Vietnam"` cho các channel `411` và `412`. Nhánh `701` không gán `UseNation`.

**ĐÃ XÁC NHẬN:** `ConfigData.lua` chỉ tải cấu hình khu vực khi `ProductLine.UseNation` khớp một khu vực được nhận diện; nếu không, file tải `src.app.common.config.data.CN.ConfigData.lua`.

### 17.2. Quyết định lựa chọn source đang áp dụng

**CƠ SỞ LÀM VIỆC — CN:** Đối với dự án dịch ngược này, sử dụng nhánh cấu hình CN làm bộ dữ liệu nền. Quyết định dựa trên giá trị Lua mặc định được đóng gói là `701`, việc Manifest đã giải mã không có entry `build_channel`, và cơ chế fallback của loader sang CN khi `UseNation` chưa được thiết lập.

**Điều kiện/giới hạn:** Đã tìm thấy phần triển khai Java của `getManifestValue()` tại `smali_classes5/org/cocos2dx/lua/AppActivity.smali`, nhưng chưa kiểm tra toàn bộ thân hàm. Vì vậy, giá trị trả về ở runtime và mọi cơ chế ghi đè khác ngoài Manifest/native vẫn chưa được xác nhận độc lập. Nhánh CN là cơ sở làm việc đã thống nhất cho phân tích; không mô tả channel runtime là đã được chứng minh tuyệt đối cho đến khi kiểm tra phương thức đó.

### 17.3. Công việc cấu hình tiếp theo

1. Kiểm tra toàn bộ phương thức `getManifestValue(Ljava/lang/String;I)Ljava/lang/String;` trong `AppActivity.smali` nếu cần xác định chắc chắn runtime.
2. Truy vết các include của nhánh CN trong `ConfigData.lua`.
3. Tìm `HeroConfig.lua` dùng chung và các file dữ liệu tướng CN dưới `app/common/config`.
4. Chỉ commit những file thực sự được nhánh CN đã chọn tải; không nhập bộ dữ liệu NHK không liên quan.

## 18. Cơ sở dữ liệu tướng CN và cấu hình hiển thị

### 18.1. File và vai trò dữ liệu

**ĐÃ XÁC NHẬN:** Các file thuộc nhánh CN sau đã được commit dưới `config/common`:

- `HeroConfig.lua`: metadata hiển thị tướng ở client và các hàm tra cứu/chuẩn hóa.
- `data/CN/ConfigData_hero.lua`: các bản ghi tướng dạng bảng.
- `data/CN/ConfigData_hero_evolution.lua`: ánh xạ có hướng từ ID tướng ban đầu sang ID sau tiến hóa.
- `data/CN/ConfigData_hero_recruitment.lua`: các bản ghi danh sách chiêu mộ.

### 18.2. Schema ConfigData_hero và số lượng bản ghi quan sát được

**ĐÃ XÁC NHẬN:** Bảng tướng CN sau khi phân tích có 1.090 bản ghi và 254 giá trị `champ_id` khác nhau. Mỗi bản ghi sử dụng các trường:

`id`, `champ_id`, `pic`, `if_show`, `if_hero`, `sex`, `intro`, `extra_intro`, `aptitude`, `role`, `star`, `nation` và `name`.

**ĐÃ XÁC NHẬN:** Các giá trị enum thô quan sát được trong file:

- `role`: 1, 2, 3.
- `star`: từ 1 đến 7.
- `aptitude`: từ 3 đến 9.
- `sex`: 1, 2.
- `if_hero`: 0, 1.
- `if_show`: 0, 1.

**ĐÃ XÁC NHẬN:** File có 242 ID tướng khác nhau với ít nhất một bản ghi `if_hero = "1"` và 12 ID khác nhau có `if_hero = "0"`. Có 142 ID khác nhau với ít nhất một bản ghi `if_show = "1"` và 113 ID có `if_show = "0"`. Đây là các tập ID có thể giao nhau, không phải số lượng loại trừ lẫn nhau; một tướng có thể có nhiều hàng/bản ghi theo sao với giá trị trường khác nhau.

**ĐÃ XÁC NHẬN:** Ví dụ: `champ_id = "1"` (pic `zhenji`) có bảy bản ghi, sao từ 1–7, với ID bản ghi từ 11–17. Điều này cho thấy `champ_id` định danh nhóm/nhân vật tướng, còn `id` phân biệt từng hàng/biến thể trong bảng. Không được mặc định `id` có thể dùng thay cho `champ_id`.

**CHƯA RÕ:** Ý nghĩa nhãn của `role`, `aptitude`, `nation`, `sex`, `if_hero` và `version` trong bảng chiêu mộ chưa được xác lập. Giữ nguyên giá trị thô cho đến khi kiểm tra được định nghĩa enum hoặc code tiêu thụ tương ứng. Các trường `intro`, `extra_intro` và `name` là khóa localization (ví dụ `fromserver_hero_40004`), không phải chuỗi hiển thị đã dịch.

### 18.3. Ánh xạ tiến hóa và chuẩn hóa ID

**ĐÃ XÁC NHẬN:** `ConfigData_hero_evolution.lua` chứa 70 ánh xạ có hướng `champ_id -> new_id`. Một số ID tạo thành chuỗi tiến hóa nhiều giai đoạn, ví dụ:

- `2 -> 502 -> 802`
- `38 -> 538 -> 838`
- `37 -> 537 -> 837 -> 81`
- `66 -> 866 -> 83`
- `44 -> 844 -> 84`

**ĐÃ XÁC NHẬN:** `HeroConfig.CheckChampId(champId)` quét bảng tiến hóa để tìm hàng có `new_id` bằng ID được truyền vào. Khi tìm thấy, hàm thay ID đó bằng `champ_id` của hàng rồi gọi đệ quy cho đến khi không còn ánh xạ tiến hóa trước đó. Như vậy, hàm chuẩn hóa ID đã tiến hóa ngược theo chuỗi tổ tiên tiến hóa về ID cơ sở/ban đầu để tra cứu hiển thị.

**Hệ quả khi triển khai:** Giữ riêng ID tướng thực tế mà người chơi đang sở hữu/đang dùng với ID cơ sở đã chuẩn hóa phục vụ hiển thị. Không ghi đè ID tướng đã tiến hóa của người chơi chỉ vì client dùng ID cơ sở để lấy ảnh chân dung, sprite, độ lệch, tỷ lệ, lật hình, particle hoặc metadata giọng nói.

### 18.4. API hiển thị HeroConfig

**ĐÃ XÁC NHẬN:** `HeroConfig.TARGET` định nghĩa chín ngữ cảnh hiển thị:

| Khóa | Giá trị | Chú thích trong source |
|---|---:|---|
| DEFAULT | 1 | Mặc định/cốt truyện/trận chiến |
| HEROFATE | 2 | Duyên phận |
| Recharge | 3 | Nạp tiền |
| Creature | 4 | Hình ảnh động |
| Card | 5 | Thẻ tăng trưởng |
| CircleCard | 6 | Ảnh chân dung hình tròn |
| God | 7 | Điện tướng vàng |
| FinalGod | 8 | Điện thần tướng |
| BattleResult | 9 | Kết quả trận chiến |

**ĐÃ XÁC NHẬN:** `heroData` chứa 130 mục cấu hình hiển thị. Bản ghi gồm `champId`, `hero_name`, `pic`, các mảng `x`, `y`, `scale`, `flipX` theo từng target, cùng `particle`, `randsound` và `pittura`. Một số mục có thêm mảng vị trí/tỷ lệ `_hw` hoặc `_jp` thay thế cho các biến thể trình bày theo product-line.

**ĐÃ XÁC NHẬN:** Các phương thức tra cứu gồm `IsHeroDataExist`, `GetName`, `GetPos`, `GetPic`, `GetScale`, `GetFlipX`, `GetParticle`, `GetHeroRandSound`, `GetHeroPittura`, `GetHeroDataByID`, `GetAllHeroId` và `CheckChampId`. Phần lớn thao tác tra cứu hiển thị theo ID đều chuẩn hóa thông qua `CheckChampId) trước.

**Ranh giới quan trọng:** `HeroConfig.lua` là cấu hình trình bày/bố trí asset, không phải nguồn có thẩm quyền cho thuộc tính chiến đấu hay công thức kỹ năng. Bảng `ConfigData_hero` là một lớp dữ liệu riêng. Không suy ra chỉ số chiến đấu từ độ lệch sprite, tỷ lệ hoặc metadata hiển thị.

### 18.5. Bảng chiêu mộ

**ĐÃ XÁC NHẬN:** `ConfigData_hero_recruitment.lua` có 140 bản ghi với 140 giá trị `champ_id` khác nhau. Các giá trị `version` thô quan sát được và số bản ghi tương ứng: 3 (46), 4 (31), 13 (24) và 14 (39).

**CHƯA RÕ:** Ý nghĩa của các giá trị `version` và mối quan hệ chính xác giữa `id` của bản ghi chiêu mộ, `id` trong bảng tướng và `champ_id` cần được kiểm tra qua UI/logic chiêu mộ cũng như các enum/config tiêu thụ chúng.

### 18.6. Phân tích dữ liệu tướng tiếp theo

1. Tìm các nơi sử dụng `ConfigData.GetData("hero")`, đặc biệt là code chọn bản ghi theo `champ_id`, `id`, `star`, `role` và `aptitude`.
2. Tìm định nghĩa enum/localization cho các trường tướng thô trước khi gán nhãn tiếng Việt.
3. Truy vết UI/logic chiêu mộ để giải thích `version` và cách chọn bản ghi.
4. Truy vết UI/logic tiến hóa để xác lập chi phí tài nguyên, điều kiện và giới hạn tiến trình; riêng bảng ánh xạ chỉ chứng minh quan hệ ID.
5. Tìm các bảng CN khác về thuộc tính tướng, kỹ năng, tăng trưởng, đột phá, thức tỉnh, tương tác trang bị/bảo vật và bonus đội hình. Giữ các công thức chiến đấu tách biệt với metadata hiển thị.

## 19. Loader cấu hình dùng chung CN và các bảng tiến trình

### 19.1. Danh sách module loader CN

**ĐÃ XÁC NHẬN:** `config/common/data/CN/ConfigData.lua` khởi tạo `ConfigData` và require các module CN sau theo thứ tự:

1. `ConfigData_c.lua`
2. `ConfigData_experience.lua`
3. `ConfigData_func.lua`
4. `ConfigData_hero.lua`
5. `ConfigData_item_access_info.lua`
6. `ConfigData_kindom.lua`
7. `ConfigData_soldier.lua`
8. `ConfigData_world_city.lua`
9. `ConfigData_world_city_road.lua`
10. `ConfigData_fog.lua`
11. `ConfigData_official.lua`
12. `ConfigData_store.lua`
13. `ConfigData_random_name.lua`
14. `ConfigData_treasure_lvlup.lua`
15. `ConfigData_token.lua`
16. `ConfigData_task.lua`
17. `ConfigData_resources_pic.lua`
18. `ConfigData_tips.lua`
19. `ConfigData_hero_recruitment.lua`
20. `ConfigData_item_transfer.lua`
21. `ConfigData_camp_city_road.lua`
22. `ConfigData_camp_city.lua`
23. `ConfigData_campaign.lua`
24. `ConfigData_guide_task.lua`
25. `ConfigData_jl_exp.lua`
26. `ConfigData_wanted_task_group.lua`
27. `ConfigData_push_message.lua`
28. `ConfigData_troop_buff.lua`
29. `ConfigData_camp_fog.lua`
30. `ConfigData_kfkingdom_division.lua`
31. `ConfigData_decoration_up_lv.lua`
32. `ConfigData_hero_evolution.lua`
33. `ConfigData_skill_evolution.lua`
34. `ConfigData_version.lua`
35. `ConfigData_nation_buff_domain.lua`
36. `ConfigData_gem_stone_lv_exp_and_activate.lua`

**Hệ quả khi triển khai:** Nhánh cấu hình CN là tập hợp các module dữ liệu có tên riêng được tải qua một entry point dùng chung. Dự án mới nên giữ sự phân tách này ở cấp domain/schema, nhưng không thực thi Lua được nhập như cấu hình server. Hãy chuyển dữ liệu source đã xác minh thành các bản ghi có schema tường minh, được kiểm tra hợp lệ, có version và có nguồn gốc.

### 19.2. Các bảng CN mới được kiểm tra

Các file sau đã được commit dưới `config/common/data/CN/` và được kiểm tra về cấu trúc bảng cũng như số lượng bản ghi.

| Bảng nguồn | Số bản ghi | Các trường | Vai trò đã xác nhận / giới hạn |
|---|---:|---|---|
| `ConfigData_c.lua` | 185 | `id`, `intro`, `param`, `type` | Tham số tổng quát có khóa; cần truy vết nơi tiêu thụ từng `param` trước khi gán ngữ nghĩa |
| `ConfigData_experience.lua` | 191 | `level`, `exp`, `champ_exp`, `reward` | Cấu hình kinh nghiệm/phần thưởng theo cấp; cần truy vết nơi tiêu thụ để phân biệt chính xác `exp` và `champ_exp` |
| `ConfigData_skill_evolution.lua` | 133 | `id`, `skill_id`, `new_skill_id` | Ánh xạ có hướng thay thế/tiến hóa ID kỹ năng; ba trường này không mã hóa điều kiện và chi phí |
| `ConfigData_soldier.lua` | 24 | `id`, `type`, `intro`, `action_name` | Ánh xạ loại/hiển thị animation binh chủng; bảng này không có chỉ số chiến đấu |
| `ConfigData_treasure_lvlup.lua` | 141 | `id`, `exp` | Ngưỡng/đường cong kinh nghiệm nâng cấp bảo vật; code sử dụng phải xác lập cách diễn giải chính xác |
| `ConfigData_troop_buff.lua` | 14 | `id`, `type`, `debuff`, `name`, `pic`, `intro`, `param` tùy chọn | Metadata danh mục buff cấp troop và chuỗi tham số; không phải toàn bộ triển khai buff chiến đấu runtime |
| `ConfigData_decoration_up_lv.lua` | 278 | `id`, `quality`, `lv`, `active_attr`, `exp` | Tiến trình cấp/phẩm chất trang sức và dấu hiệu kích hoạt thuộc tính; payload/tác dụng thuộc tính vẫn cần bảng liên quan và code tiêu thụ |
| `ConfigData_jl_exp.lua` | 151 | `id`, `exp` | Đường cong tiến trình kinh nghiệm; subsystem được viết tắt là `jl` vẫn CHƯA RÕ |

**ĐÃ XÁC NHẬN:** Các trường trong bảng Lua đã kiểm tra được tuần tự hóa dưới dạng chuỗi trong source, kể cả ID và giá trị trông giống số. Lớp database/import mới phải phân tích trường số một cách có chủ đích theo schema từng trường; không chuyển đổi mọi chuỗi thành số trên toàn cục vì các trường như khóa localization, tên action và biểu thức tham số ghép vẫn là văn bản.

### 19.3. Ranh giới bằng chứng và ngữ nghĩa chưa được giải quyết

- **ĐÃ XÁC NHẬN:** `ConfigData.lua` tải các module nêu trên cùng 27 module bổ sung được liệt kê tại §19.1.
- **ĐÃ XÁC NHẬN:** `ConfigData_skill_evolution` chứa ID kỹ năng nguồn và đích, nhưng bản thân nó không chứng minh điều kiện tiến hóa, việc tiêu hao tài nguyên hoặc hiệu ứng trong chiến đấu.
- **ĐÃ XÁC NHẬN:** `ConfigData_troop_buff` bao gồm khóa localization dễ đọc, ID icon, cờ debuff, ID type và chuỗi tham số rút gọn tùy chọn.
- **CHƯA RÕ:** Code tiêu thụ từng bảng chưa được truy vết từ đầu đến cuối. Cụ thể, ý nghĩa của `ConfigData.c.type/param`, `experience.exp/champ_exp`, `jl_exp`, `soldier.type`, `decoration.active_attr` và token tham số troop-buff vẫn chưa được xác minh.
- **CHƯA RÕ:** Các bảng này không xác lập đầy đủ mô hình chỉ số cơ bản tướng, công thức sát thương kỹ năng, initiative của troop hoặc cơ chế giải quyết kết quả chiến đấu có thẩm quyền.

### 19.4. Hàm ý đối với hệ thống admin/cấu hình

Các nội dung dưới đây là **yêu cầu thiết kế cho dự án tái triển khai Hoa Linh**, không phải khẳng định về kiến trúc server gốc của CTXD:

1. Mỗi nhóm cấu hình được nhập phải có schema, quy tắc kiểm tra hợp lệ và version riêng.
2. Admin phải chỉnh sửa các trường có cấu trúc thay vì sửa trực tiếp văn bản Lua thô hoặc blob đã tuần tự hóa không rõ cấu trúc.
3. Các trường source ghép như `param` chỉ được phân tích thành cấu trúc domain có kiểu sau khi hiểu được cú pháp và nơi tiêu thụ; phải giữ lại giá trị thô ban đầu để truy xuất nguồn gốc.
4. Mỗi bản ghi được nhập cần lưu nguồn gốc: nhánh APK (cơ sở làm việc CN), file nguồn, ID bản ghi nguồn, đợt import và trạng thái rà soát.
5. Thay đổi cấu hình cần được đưa vào vùng chờ, kiểm tra hợp lệ, so sánh diff, phê duyệt và phát hành thành một version bất biến. Game server phải ghim vào hoặc chủ động chuyển đổi sang version cấu hình đã phát hành.
6. Trạng thái người chơi runtime và inventory/tiến trình có thể thay đổi phải được lưu riêng với cấu hình cân bằng game tĩnh.
7. Các thao tác admin làm thay đổi kinh tế trực tiếp, trạng thái người chơi hoặc dữ liệu cân bằng đã phát hành phải có kiểm tra quyền và sự kiện audit.

### 19.5. Đợt phân tích tiếp theo

1. Kiểm tra lớp truy cập cấu hình dùng chung (ví dụ `ConfigData.GetData`, bộ tạo lookup/index và logic reload) để hiểu cách các bảng được đánh chỉ mục và tiêu thụ.
2. Truy vết nơi tiêu thụ các bảng `experience`, `skill_evolution`, `soldier`, `treasure_lvlup`, `troop_buff`, `decoration_up_lv` và `jl_exp`.
3. Kiểm tra các module CN còn lại trong §19.1, ưu tiên chỉ số/kỹ năng tướng, vật phẩm/trang bị, tiến trình, nhiệm vụ/phần thưởng, thành trì/thế giới và kinh tế.
4. Xây dựng danh mục asset/UI từ cây source CTXD một cách riêng biệt với đặc tả dữ liệu và battle. Ghi lại mã màn hình, đường dẫn tài nguyên, lớp UI component, điểm vào điều hướng và các phụ thuộc chức năng.
5. Giữ đặc tả kiến trúc tổng thể Hoa Linh tách biệt với ghi chú dịch ngược source: tài liệu thứ hai ghi nhận bằng chứng; tài liệu thứ nhất ghi nhận quyết định triển khai và yêu cầu đã được chấp thuận cho hệ thống mới.


## 20. Ánh xạ nơi sử dụng cấu hình vào các module chức năng

### 20.1. Bằng chứng về nơi tiêu thụ cấu hình trong source Lua bản địa hóa

Việc tìm kiếm trên cây source `assets/src` đã trích xuất cho thấy các tham chiếu trực tiếp sau:

| Khóa cấu hình | File sử dụng | Ngữ cảnh sử dụng đã xác nhận |
|---|---|---|
| `skill_evolution` | `app/battle/BattleHelper.lua` | Duyệt các cặp tiến hóa khi xử lý ID kỹ năng |
| `jl_exp` | `app/equipment/view/TabEquipRefine.lua` | Đọc bảng vào biến cục bộ `xml` cho giao diện tinh luyện trang bị |
| `treasure_lvlup` | `app/equipment/view/TabTreasureStrength.lua` | Gán bảng vào `self.treasureExp` để cường hóa bảo vật |
| `experience` | `app/hero/view/HeroLvUpgradeView.lua` | Đọc bảng phục vụ giao diện tăng cấp tướng |
| `soldier` | `app/hero/view/TabHeroAttr.lua` | Tải dữ liệu binh chủng trong tab thuộc tính tướng |
| `soldier` | `app/worldbase/control/WArmyMgr.lua` | Tải định nghĩa binh chủng cho quản lý quân đội thế giới |
| `soldier` | `app/worldpve/control/PArmyMgr.lua` | Tải định nghĩa binh chủng cho quản lý quân đội PvE |
| `decoration_up_lv` | `app/suits/view/TabSuitsLv.lua` | Đọc bảng phục vụ tiến trình cấp độ bộ trang phục/trang sức |
| `c` | `app/worldbase/control/WSendMgr.lua` | Đọc các mục cấu hình tổng quát trong luồng quản lý gửi quân thế giới |

**ĐÃ XÁC NHẬN:** Các tham chiếu này chứng minh những nhóm cấu hình nêu trên được sử dụng trong các hệ thống tăng cấp tướng, tinh luyện trang bị, cường hóa bảo vật, tiến trình bộ trang phục, xử lý ID kỹ năng chiến đấu và quản lý quân đội thế giới/PvE.

**CHƯA RÕ:** Kết quả tìm kiếm chưa hiển thị toàn bộ hàm tiêu thụ, các điều kiện xung quanh, công thức, chi phí tài nguyên hoặc payload gửi lên server. Không suy ra chi phí tăng cấp chính xác hay ngữ nghĩa chiến đấu chỉ từ việc truy cập bảng cấu hình.

### 20.2. Bản đồ domain cho dự án tái triển khai Hoa Linh

Bản đồ domain dưới đây là đề xuất tái triển khai được suy ra từ các vị trí tiêu thụ đã xác nhận; không có nghĩa CTXD sử dụng cùng kiến trúc server:

- **Tiến trình tướng (Hero Progression):** kinh nghiệm tướng và yêu cầu tăng cấp.
- **Tiến hóa kỹ năng (Skill Evolution):** ánh xạ từ ID kỹ năng cũ sang ID kỹ năng sau tiến hóa; điều kiện/chi phí cần được xác minh qua các nơi sử dụng khác.
- **Danh mục quân đội và binh chủng (Army and Soldier Catalog):** định nghĩa binh chủng dùng chung trong quản lý quân đội thế giới và PvE, đồng thời được tham chiếu trong tab thuộc tính tướng.
- **Tinh luyện trang bị (Equipment Refinement):** tiến trình kinh nghiệm tinh luyện.
- **Cường hóa bảo vật (Treasure Strengthening):** tiến trình kinh nghiệm bảo vật.
- **Tiến trình bộ trang phục/trang sức (Suit/Decoration Progression):** phẩm chất, cấp độ, kinh nghiệm và kích hoạt thuộc tính.
- **Điều phối quân đội thế giới (World Army Dispatch):** tra cứu cấu hình tổng quát `c` trong luồng của manager gửi quân.
- **Tương thích kỹ năng chiến đấu (Battle Skill Compatibility):** việc BattleHelper sử dụng ánh xạ tiến hóa kỹ năng.

### 20.3. Khoảng trống quan trọng trong lớp nạp cấu hình

**CHƯA RÕ:** Lần tìm kiếm đầu tiên chưa tìm thấy phần triển khai `Config.GetData` hoặc lớp truy cập cấu hình tổng quát. Code tiêu thụ gọi `Config.GetData(...)`, trong khi các module dữ liệu CN gán bảng vào `ConfigData.<table>`. Cần tìm cầu nối giữa hai lớp này — khởi tạo module, chuẩn hóa khóa, đánh chỉ mục, cache và hành vi tra cứu — trước khi xác định hợp đồng repository/API tương đương ở phía server.

### 20.4. Nội dung cần kiểm tra tiếp

1. Tìm file source định nghĩa `Config.GetData` cùng logic khởi tạo và xây dựng index.
2. Kiểm tra đầy đủ các hàm tiêu thụ trong chín file đã liệt kê, bao gồm helper lân cận và payload gửi request lên server.
3. Truy vết nơi sử dụng `troop_buff` bằng cách tìm ID buff, khóa icon/tên và cơ chế đăng ký bảng cấu hình; không tìm thấy kết quả trực tiếp cho `GetData("troop_buff")` không chứng minh bảng này không được sử dụng.
4. Tiếp tục phân loại riêng hành vi UI, phần hiển thị phía client và quy tắc có thẩm quyền ở server.

## 21. Lớp truy cập cấu hình (ĐÃ XÁC NHẬN)

Nguồn: `config/common/Config.lua` (được tải lên từ source client bản địa hóa).

### 21.1. Khởi tạo và registry dữ liệu

- `require "src.app.common.config.ConfigData"` tải module tổng hợp dữ liệu cấu hình.
- `Config.xml = ConfigData or {}` gán registry tổng hợp vào lớp truy cập `Config`.
- `Config.Init()` xây dựng hai bảng tra cứu tướng:
  - `Config.tHERO_ID = Config.GetDataWithId("hero", "id")`
  - `Config.tCHAMP_ID = Config.GetDataWithId("hero", "champ_id")`

### 21.2. Các phương thức truy cập

- `Config.GetData(key)` trả về trực tiếp `Config.xml[key]`. Hàm không clone dữ liệu, không kiểm tra hợp lệ và không bảo vệ trường hợp khóa không tồn tại.
- `Config.GetDataWithId(key, id)` thực hiện:
  1. Đọc bảng nguồn thông qua `GetData`.
  2. Kiểm tra hàng đầu tiên có trường được yêu cầu hay không, sử dụng `tostring(id)`.
  3. Duyệt bảng bằng `ipairs`.
  4. Tạo một bảng tra cứu mới, dùng `v[tostring(id)]` làm khóa và trỏ mỗi giá trị đến hàng gốc tương ứng.
- Nếu trùng khóa, bản ghi xuất hiện sau sẽ ghi đè bản ghi trước vì phép gán diễn ra theo thứ tự duyệt.
- Bảng tra cứu được tạo lại ở mỗi lần gọi; cách triển khai này không có cache index dùng chung.
- Phần triển khai giả định dữ liệu là bảng dạng mảng và không rỗng. Dữ liệu bị thiếu hoặc bảng rỗng có thể gây lỗi trước khi trả về một thông báo lỗi được kiểm soát.

### 21.3. Giới hạn theo bằng chứng

- **ĐÃ XÁC NHẬN:** Chỉ các index theo `hero.id` và `hero.champ_id` được giữ lại rõ ràng trong `Config.Init()`.
- **ĐÃ XÁC NHẬN:** Những nơi gọi `GetDataWithId` khác sẽ nhận một bảng tra cứu mới, trừ khi chính nơi gọi lưu lại kết quả.
- **CHƯA RÕ:** Thứ tự khởi động chính xác và vị trí gọi `Config.Init()`.
- **CHƯA RÕ:** Có loader cấp trên nào chuẩn hóa khóa của các hàng, kiểm tra ID trùng hoặc bảo đảm bảng không rỗng hay không.
- **CHƯA RÕ:** Cấu hình có thẩm quyền phía server có dùng cùng schema hay dùng nguồn dữ liệu khác.

### 21.4. Hàm ý thiết kế cho Hoa Linh (đề xuất, không phải hành vi CTXD)

Nên triển khai registry cấu hình có kiểu dữ liệu rõ ràng, bao gồm:

- Kiểm tra schema trước khi kích hoạt.
- Khai báo tường minh index chính và index thay thế.
- Cảnh báo khi trùng khóa hoặc thiếu khóa.
- Snapshot cấu hình bất biến, có version.
- Xây dựng và cache index một lần cho mỗi version cấu hình.
- Publish/rollback nguyên tử và lưu lịch sử audit trong Admin.
- Tách dữ liệu hiển thị phía client khỏi tham số gameplay có thẩm quyền phía server.

Không sao chép hành vi âm thầm ghi đè khi trùng ID của CTXD. Khóa chính bị trùng phải là lỗi khiến quá trình kiểm tra/publish không được thông qua.

## 22. Các domain cấu hình và cơ chế lựa chọn khu vực (ĐÃ XÁC NHẬN)

Nguồn: `config/source/data/CN/ConfigData.lua`, `config/source/ConfigData.lua`, `config/source/ProductLine.lua`, `config/source/GameConfig.lua` và `config/source/StaticData.lua`.

### 22.1. Danh mục module cấu hình CN

Loader CN yêu cầu 36 module dữ liệu (không tính chính file loader):

- **Cốt lõi/tổng quát:** `c`, `func`, `tips`, `version`, `random_name`, `push_message`.
- **Tướng và chiến đấu:** `hero`, `hero_evolution`, `skill_evolution`, `soldier`, `troop_buff`.
- **Tiến trình/trang bị:** `experience`, `jl_exp`, `treasure_lvlup`, `decoration_up_lv`, `gem_stone_lv_exp_and_activate`.
- **Vật phẩm/kinh tế:** `item_access_info`, `item_transfer`, `store`, `token`.
- **Nhiệm vụ/nội dung:** `task`, `guide_task`, `wanted_task_group`, `campaign`.
- **Thế giới/bản đồ:** `world_city`, `world_city_road`, `fog`, `kindom`, `official`, `kfkingdom_division`, `nation_buff_domain`.
- **Bản đồ doanh trại/PvE:** `camp_city`, `camp_city_road`, `camp_fog`.
- **Tài nguyên hiển thị:** `resources_pic`.

Danh sách thư mục repository chứa loader cùng đầy đủ 36 file module CN mà loader yêu cầu. Điều này xác nhận tập phụ thuộc được khai báo trong loader CN đều hiện diện trong cây source đã tải lên.

### 22.2. Lựa chọn dữ liệu theo khu vực

File `ConfigData.lua` cấp cao nhất lựa chọn loader khu vực dựa trên `ProductLine.UseNation`:

- Đài Loan -> HK
- Hàn Quốc -> KOR
- Việt Nam -> VN
- Indonesia -> IDN
- Singapore -> XM
- Nhật Bản -> JP
- Mỹ -> EN
- Các trường hợp còn lại -> CN

Trong `ProductLine.lua`, các build channel 411/412 gán `UseNation = "Vietnam"`; channel 701 đi theo nhánh mặc định và không gán quốc gia/khu vực. Vì vậy, APK bản địa hóa đã biết sử dụng channel 701 sẽ chọn loader CN, phù hợp với baseline CN đang được dùng để phân tích.

### 22.3. Định tuyến product/server khi chạy

`GameConfig.lua` ánh xạ các nhóm build channel sang product ID và cấu hình host máy chủ file. Ví dụ, channel 701/702 ánh xạ sang `product_id 70`; nhóm Việt Nam 411/412 ánh xạ sang `product_id 41`.

Đây là vấn đề riêng với việc chọn loader dữ liệu Lua theo khu vực: ánh xạ channel sang product và lựa chọn cấu hình theo quốc gia có liên hệ với nhau thông qua giá trị build channel, nhưng không phải cùng một cơ chế.

**Lưu ý vận hành:** Các endpoint trong cấu hình client được dịch ngược là cấu hình lịch sử; không được tái sử dụng chúng làm hạ tầng production cho Hoa Linh.

### 22.4. Loader dữ liệu tĩnh XML riêng biệt

`StaticData.lua` là một luồng dữ liệu riêng:

- File XML được tải từ `Data/Game/Config/`.
- `GetStaticData(file)` tải từng file XML theo kiểu lazy-load, tức chỉ tải khi được truy cập lần đầu.
- Các hàng đã phân tích được cache trong `StaticData.xml[file]`.
- Thuộc tính XML được sao chép vào các hàng dưới dạng thuộc tính chuỗi.

Điều này có nghĩa CTXD có ít nhất hai domain cấu hình cần kiểm kê độc lập:

1. Các module bảng Lua được tải qua `ConfigData` / `Config`.
2. Các bảng XML tĩnh được tải lazy-load qua `StaticData`.

### 22.5. Hàm ý kiến trúc Hoa Linh (đề xuất)

Hệ thống cấu hình Admin nên phân biệt:

- Định tuyến deployment/server (môi trường, khu vực, nhóm máy chủ).
- Gói nội dung theo khu vực và locale.
- Các bảng cân bằng gameplay.
- Dữ liệu tĩnh và metadata hiển thị.
- Tài nguyên chỉ dùng phía client và quy tắc gameplay có thẩm quyền phía server.

Nên dùng các bản ghi môi trường và khu vực được khai báo tường minh thay vì các điều kiện ngầm dựa trên build channel. Endpoint và thông tin xác thực phải được lưu trong secrets/cấu hình triển khai, không đặt trong bảng cân bằng game. Mỗi gói cấu hình được phát hành cần khai báo version schema, khu vực, build game tương thích, checksum nội dung và trạng thái kích hoạt.

---

- 2026-12-15: Bổ sung bản dịch các mục 20–22 từ đặc tả tiếng Anh mới nhất: nơi tiêu thụ cấu hình, lớp truy cập Config, loader CN, lựa chọn khu vực và luồng XML StaticData.


## 23. Truy vết consumer của mở khóa tính năng, cửa hàng và nhiệm vụ (ĐÃ XÁC NHẬN / MỘT PHẦN)

Nguồn là các file consumer đã tải lên dưới `analysis/consumers/app/` và các bảng CN dưới `config/source/data/CN/`. Phần này chỉ ghi nhận hợp đồng quan sát được ở client, không khẳng định đã tiếp cận phần triển khai server.

### 23.1. Trạng thái mở khóa tính năng do server quản lý

- `UnLockMgr` nạp metadata chức năng tĩnh từ `Config.GetData("func")`, nhưng khởi tạo danh sách chức năng đã mở khóa của người chơi riêng biệt từ danh sách do server cung cấp.
- Push mở khóa mang ID chức năng trong `data.num`; client thêm ID đó vào tập đã mở khóa cục bộ và xóa các dấu khóa tương ứng.
- `GetUnLockState` kiểm tra phần tử có thuộc danh sách hay không; `-1` được xem là luôn mở khóa.
- Trường `conditions` được hiển thị như văn bản giải thích. Consumer đã kiểm tra không có bộ đánh giá biểu thức nào.
- `FunctionNewMgr` đối chiếu `itemId` trong push với `func_id`; `show == 0` trong danh mục quyết định bản ghi có được xếp hàng để thông báo mở khóa hay không.
- `UIPowerAccess` lấy đề xuất tăng sức mạnh qua `player@getStrongerWays`; phản hồi gồm metadata mở khóa/trình bày như `opened` và `limitFunc`.

### 23.2. Thao tác cửa hàng được ủy quyền cho StoreData

- Việc chọn danh mục cửa hàng được ủy quyền cho `StoreConstant.GetTypes`.
- Tải danh sách bắt đầu với `name = "getList"` và `type` cửa hàng đã chọn.
- Mua hàng bắt đầu với `name = "buy"`, `storeId` gửi lên server và `num` được yêu cầu.
- Client thực hiện kiểm tra sơ bộ số lượt mua còn lại, điều kiện/chi phí và chọn số lượng. Sau khi data manager báo thành công, client cập nhật phần trình bày inventory/tiền tệ.
- Bảng cửa hàng tĩnh CN có 272 bản ghi với các trường `id`, `type`, `items`, `times`, `cost` và `limit` tùy chọn. `type` có 30 giá trị phân biệt. Descriptor phần thưởng, chi phí và giới hạn được mã hóa dưới dạng chuỗi.
- `StoreData.lua` và `StoreConstant.lua` không có trong thư mục consumer được tải lên ở thời điểm phân tích trước đó, vì vậy việc phân tích descriptor chính xác, cấu trúc phản hồi, cửa sổ reset và ánh xạ danh mục cửa hàng vẫn CHƯA RÕ trong phạm vi phần đặc tả battle này.

### 23.3. Giao thức nhiệm vụ thông thường

Client định nghĩa loại danh sách nhiệm vụ 3 (chính), 4 (thành tựu), 5 (hằng ngày) và 10 (nhánh), cùng trạng thái người chơi 1 (chưa nhận), 2 (đang thực hiện), 3 (hoàn thành và đã nhận thưởng) và 4 (thất bại).

- `task@getList` nhận loại nhiệm vụ và trả về `data.tasks`; dữ liệu nhiệm vụ hằng ngày còn có `dailyLive`.
- `push@taskRequestChange` cập nhật mục tiêu/request theo `taskVid` và `requestId`, gồm tiến độ hiện tại và tiến độ yêu cầu.
- `push@taskChange` cập nhật trạng thái cấp nhiệm vụ.
- `task@getRewards` nhận `type` và `vid`; phản hồi thành công cung cấp `rewardList`.
- Hoạt động hằng ngày dùng `push@dailyLiveness` và `task@getDailyTaskBoxReward`.

Bảng task tĩnh là domain riêng: 757 hàng với `id`, `type`, `sub_type`, `intro`, `access`, `next_task_id` và `name` tùy chọn. Phân bố `type` cấu hình thô (3/4/7/14) không phải enum loại danh sách nhiệm vụ. Cụ thể, `WRwjxMgr` chọn các hàng config có `type == "14"` và lập chỉ mục theo `id` để hiển thị nhiệm vụ hướng dẫn thế giới. Mọi hàng task CN đều có `next_task_id`; 0 là dấu kết thúc, mọi đích khác 0 đều tồn tại trong bảng. Bốn hàng type 14 tạo thành chuỗi `15001 -> 15002 -> 15003 -> 15004 -> 0`.

### 23.4. Hoạt động quốc gia và liên server

Các manager nhiệm vụ quốc gia được điều khiển bằng snapshot server và push event. Code đã kiểm tra định tuyến việc lấy chiếu thư qua namespace thường, liên server và viễn chinh, đồng thời dùng endpoint nhận thưởng riêng cho viễn chinh. Các manager này xác lập trường và tên event mà client nhìn thấy, nhưng không xác lập lịch, cách phân giải vòng, tính điểm, điều kiện tham gia hoặc cách tính thưởng có thẩm quyền.

### 23.5. Hàm ý đối với battle/game server

1. Định nghĩa chức năng, quyền mở khóa theo từng người chơi và chính sách thông báo mở khóa phải là các thực thể riêng.
2. Mua cửa hàng phải được game server kiểm tra và commit nguyên tử; kiểm tra khả năng chi trả/giới hạn phía client chỉ mang tính tham khảo.
3. Định nghĩa nhiệm vụ, instance nhiệm vụ của người chơi, tiến độ mục tiêu, chuyển tiếp và nhận thưởng phải là các bản ghi/dịch vụ riêng.
4. Nhận thưởng nhiệm vụ và mua cửa hàng phải idempotent, gắn transaction với sổ cái tiền tệ/inventory.
5. Hoạt động quốc gia và liên server cần trạng thái domain và lịch riêng do server quản lý, ngay cả khi tái sử dụng primitive mục tiêu/phần thưởng chung.
6. Chỉ giữ tên giao thức client gốc làm bằng chứng dịch ngược. Hoa Linh nên cung cấp API có version và kiểu dữ liệu rõ ràng, thay vì sao chép envelope truyền tải chưa được tài liệu hóa.

### 23.6. Bằng chứng còn thiếu

- Tải lên `StoreData.lua` và `StoreConstant.lua` để xác định ánh xạ danh mục cửa hàng và cách phân tích phản hồi chính xác.
- Truy vết handler server cho cửa hàng, nhiệm vụ thông thường, mở khóa và request nhiệm vụ quốc gia.
- Kiểm tra bốn định nghĩa task type 14 và consumer model/view tương ứng.
- Xác định `next_task_id` có hỗ trợ phân nhánh hay không và tiến trình nhiệm vụ do server lựa chọn hay không.

---

- 2026-12-15: Bổ sung bản dịch mục 23 từ đặc tả tiếng Anh, phản ánh truy vết consumer cho mở khóa tính năng, cửa hàng, nhiệm vụ thường và hoạt động quốc gia/liên server.
