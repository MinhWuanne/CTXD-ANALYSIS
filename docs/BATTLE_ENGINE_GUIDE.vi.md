# CTXD — Giải thích hệ thống chiến đấu và dữ liệu bằng tiếng Việt dễ hiểu

> Mục đích: Giúp người đọc hiểu tài liệu `BATTLE_ENGINE_SPEC.vi.md` mà không cần phải biết trước nhiều về Lua hoặc kiến trúc game.
> Đối tượng đọc: Người đang nghiên cứu source CTXD và muốn xây dựng lại một webgame có cơ chế tương tự.
> Cách đọc: Đọc tài liệu này trước để hiểu bức tranh tổng thể; khi cần kiểm tra chính xác tên hàm, trường dữ liệu hoặc bằng chứng trong source, mở đặc tả kỹ thuật.
> Lưu ý: Đây là phần giải thích lại những gì đã quan sát được trong source client. Nó không biến những điểm chưa rõ thành sự thật và không khẳng định đã tìm ra toàn bộ thuật toán chiến đấu phía server.

## 1. Trước tiên: ta đang nghiên cứu cái gì?

Hãy tưởng tượng game có hai phần lớn:

- **Bộ não quyết định trận đấu:** quyết định ai đánh, đánh ai, trúng hay trượt, gây bao nhiêu sát thương, buff nào có tác dụng và cuối cùng bên nào thắng.
- **Người kể lại trận đấu:** nhận kết quả rồi làm cho người chơi nhìn thấy tướng di chuyển, ra chiêu, hiện số sát thương, nhận buff, chết hoặc hồi sinh.

Source chúng ta đang kiểm tra chủ yếu cho thấy phần thứ hai: **client nhận dữ liệu trận đấu và phát lại nó trên màn hình**.

Ví dụ đơn giản:

1. Người chơi bấm vào nút đánh hoặc trận đấu bắt đầu.
2. Hệ thống battle xử lý và tạo ra dữ liệu về những gì xảy ra.
3. Client nhận dữ liệu: tướng nào hành động, mục tiêu nào bị ảnh hưởng, sát thương bao nhiêu, buff nào được thêm hoặc xóa.
4. Client lần lượt phát các hành động đó thành hoạt ảnh và cập nhật trạng thái hiển thị.

Điểm rất quan trọng: nhìn thấy client hiển thị một đòn đánh gây 10.000 sát thương **không có nghĩa** client đã tự tính ra con số 10.000. Có thể con số đó đã được gửi đến từ hệ thống xử lý trận đấu. Những source hiện tại nghiêng về cách hiểu này, nhưng chưa đủ để kết luận mọi chế độ battle đều hoạt động giống nhau.

## 2. Những khái niệm cần hiểu trước

| Từ trong source | Hiểu đơn giản |
|---|---|
| Client | Phần game chạy trên máy người chơi, hiển thị giao diện và hoạt ảnh |
| Server | Máy chủ xử lý dữ liệu chung, tài khoản, trận đấu và kết quả theo logic của game |
| Snapshot | Ảnh chụp trạng thái trận đấu tại một thời điểm: hai bên có ai, HP bao nhiêu, đội hình thế nào... |
| Round | Một gói/đợt dữ liệu trận đấu mà client xử lý; không nên tự hiểu nó luôn là một lượt đánh của một tướng |
| Action / Act | Một việc xảy ra trong trận: dùng kỹ năng, gây sát thương, hồi máu, thêm buff, xóa buff... |
| Action con | Việc phát sinh từ một action khác, ví dụ dùng kỹ năng rồi gây sát thương hoặc thêm hiệu ứng |
| Buff | Hiệu ứng đang gắn lên tướng/đơn vị, có thể tăng giảm chỉ số hoặc tạo trạng thái đặc biệt |
| Payload | Gói dữ liệu chứa thông tin mà một hàm hoặc hệ thống nhận được |
| Replay | Phát lại diễn biến trận đấu từ dữ liệu đã có |
| Config | Dữ liệu cấu hình: tên, ID, cấp, hình ảnh, tham số, bảng tiến trình... |
| Factory | Bộ phận chọn và tạo đúng loại đối tượng dựa trên dữ liệu đầu vào |
| Scheduler | Bộ điều phối, quyết định việc nào được chạy trước và khi nào chuyển sang việc tiếp theo |

## 3. Một trận đấu đi qua những bước nào?

Có thể hình dung luồng chính như một dây chuyền:

```text
Dữ liệu trận đấu được gửi đến
          |
          v
BattleMgr tiếp nhận
          |
          v
BattleScheduler xếp hàng dữ liệu
          |
          v
RoundFactory tạo từng round
          |
          v
RoundBattleRunning đọc danh sách action
          |
          v
ActFactory tạo từng action
          |
          v
ActPlayerFactory chọn cách trình bày action
          |
          v
Màn hình hiển thị tướng đánh, nhận sát thương, buff...
```

Giải thích từng phần:

1. **BattleMgr — cửa tiếp nhận:** nhận dữ liệu trận đấu, dữ liệu các round và dữ liệu kết thúc trận. Khi người chơi yêu cầu dùng tuyệt kỹ, nó cũng gửi yêu cầu đó đi.
2. **BattleScheduler — người điều phối:** kiểm tra dữ liệu có đúng thứ tự không, xếp round vào hàng đợi và quyết định khi nào phát round tiếp theo.
3. **RoundFactory — bộ tạo round:** nhìn loại dữ liệu nhận được để tạo đúng kiểu round.
4. **RoundBattleRunning — bộ xử lý round đang đánh:** đọc danh sách các action nằm trong round.
5. **ActFactory — bộ tạo hành động:** dựa vào loại action để tạo đối tượng tương ứng, chẳng hạn đánh, hồi phục hoặc thêm buff.
6. **ActPlayerFactory — bộ chọn cách phát:** chọn lớp chịu trách nhiệm thể hiện action đó trên màn hình.
7. **Player... — người thực hiện hoạt ảnh:** cập nhật tướng, hiệu ứng, số sát thương và trạng thái hiển thị.

Có thể ví von: BattleMgr nhận kịch bản, Scheduler sắp lịch, Factory phân vai, còn Player diễn lại từng cảnh.

## 4. Round không đồng nghĩa với một lượt đánh của một tướng

Đây là chỗ rất dễ hiểu nhầm.

Trong source có dữ liệu round và có danh sách action nằm trong round. Một round có thể chứa nhiều action, thậm chí action lồng nhau.

Do đó:

- Round là một đơn vị dữ liệu/đơn vị xử lý của hệ thống phát lại.
- Action là một sự kiện cụ thể trong diễn biến.
- Không thể chỉ nhìn số round để kết luận tướng nào được đi trước.
- ID thông điệp cũng không phải tốc độ hoặc thứ tự ưu tiên của tướng.

Ví dụ minh họa (chỉ để hiểu cấu trúc, không phải dữ liệu trận đấu thật):

Một round có thể chứa:
- Tướng A dùng kỹ năng.
- Kỹ năng đó gây sát thương lên B.
- Đồng thời tạo hiệu ứng lên C.
- Hiệu ứng lại làm phát sinh một hành động hồi phục hoặc sát thương khác.

Tất cả có thể thuộc cùng một round, nhưng là nhiều action có quan hệ với nhau.

## 5. Action cha và action con: hiểu như một chuỗi nguyên nhân – kết quả

Trong source, một action có thể có trường `next`. Trường này chứa các action phát sinh tiếp theo.

Hãy tưởng tượng:

```text
A dùng kỹ năng
   |
   +--> B nhận sát thương
   |
   +--> C nhận sát thương
   |
   +--> D bị thêm hiệu ứng
              |
              +--> D mất HP do hiệu ứng
```

- Action cha là sự kiện khởi đầu, ví dụ dùng kỹ năng.
- Action con là những kết quả hoặc sự kiện nối tiếp.
- Action cháu là sự kiện phát sinh từ một action con.

Điều này quan trọng vì nếu xây dựng lại game, ta không nên chỉ lưu một dòng kiểu “A đánh B”. Ta cần mô hình đủ linh hoạt để biểu diễn một kỹ năng ảnh hưởng nhiều mục tiêu và kéo theo nhiều hiệu ứng khác.

## 6. Vì sao có action chạy cùng lúc?

Source tạo các nhóm action (ActGroup).

Có thể hiểu cơ chế như sau:

- Các action gốc được xếp theo thứ tự danh sách.
- Mỗi action gốc có nhóm action con của riêng nó.
- Những action nằm trong cùng một nhóm được khởi chạy đồng thời.
- Nhóm tiếp theo chỉ được bắt đầu khi nhóm hiện tại đã hoàn tất và không còn action đang khóa tiến trình round.

Ví dụ:

```text
Nhóm 1: A tung kỹ năng
          |
          v
Nhóm 2: B nhận sát thương   C nhận sát thương
          |                    |
          +---------+----------+
                    v
Nhóm 3: Hiệu ứng tiếp theo
```

Trong ví dụ, B và C có thể cùng nhận tác động trong một nhóm. Hệ thống không nhất thiết phải đợi hiển thị xong B rồi mới bắt đầu C.

Tuy nhiên, “chạy đồng thời” ở đây là cách client tổ chức phát lại/hoạt ảnh. Không được tự suy ra rằng server cũng tính toán song song theo đúng cách đó.

## 7. Sát thương: điều gì đã biết và điều gì chưa biết?

Trong dữ liệu action gây sát thương, source đọc được các trường như:

- `hp`: lượng sát thương được sử dụng khi phát lại.
- `crit`: có phải chí mạng hay không.
- `extraHp`: phần sát thương bổ sung.
- `reduceHp`: lượng sát thương bị giảm.
- `equipEffect`: các ID hiệu ứng trang bị liên quan.

Điều này cho thấy client nhận được thông tin khá cụ thể để trình bày đòn đánh.

Ví dụ minh họa:

Server hoặc hệ thống tạo kết quả gửi một action có thông tin:
- Mục tiêu B bị trừ 10.000 HP.
- Đòn đánh là chí mạng.
- Có thêm một hiệu ứng trang bị.

Client dùng các dữ liệu này để hiển thị hoạt ảnh và số sát thương.

### Một điểm dễ nhầm: nhiều hit không có nghĩa là nhiều lần tính sát thương độc lập

Một số kỹ năng có nhiều hit. Hàm `GenerateMulitDamage` chia tổng sát thương được cung cấp thành các con số nhỏ hơn để hiển thị từng hit.

Ví dụ tổng sát thương đã được xác định là 10.000, client có thể chia thành:
- Hit 1: 2.000
- Hit 2: 3.000
- Hit 3: 5.000

Tổng vẫn là 10.000. Đây là ví dụ minh họa, không phải công thức chia cố định của game.

**Chưa thể kết luận từ phần source đã kiểm tra:**
- Công thức sát thương cơ bản.
- Cách tính công kích, phòng thủ, xuyên giáp.
- Công thức chí mạng và kháng chí mạng.
- Thứ tự áp dụng giảm sát thương, khiên và các hiệu ứng.
- Cách server xác định ai đánh trước.

Vì vậy, đừng lấy hàm chia sát thương hiển thị làm công thức tính sát thương thật.

## 8. Buff: không chỉ là một biểu tượng trên đầu tướng

Buff là một hệ thống có nhiều lớp.

Có thể chia đơn giản thành ba nhóm mà source đang biểu diễn:

1. **STATUS — trạng thái:** ví dụ choáng, phong ấn, khiên hoặc trạng thái đặc biệt.
2. **ATTR — thay đổi thuộc tính:** ví dụ tăng hoặc giảm một chỉ số.
3. **LINKING — liên kết:** hiệu ứng có liên quan đến một hoặc nhiều vị trí/đơn vị khác.

Một buff thường có:
- ID loại buff (`buffId`).
- ID riêng của lần xuất hiện buff (`uId`).
- Số round tồn tại (`round`).
- Số round hiện tại (`curRound`).
- Các command mô tả tác dụng.

### Vì sao cần cả buffId và uId?

Hãy tưởng tượng cùng một loại độc có thể được áp dụng nhiều lần hoặc có nhiều instance khác nhau.

- `buffId` cho biết đây là loại buff nào.
- `uId` giúp phân biệt chính xác lần áp dụng buff nào.

Khi xóa buff, dùng ID instance giúp tránh xóa nhầm một hiệu ứng khác cùng loại.

### Buff có thể kéo theo action khác

Thêm hoặc xóa buff đôi khi không chỉ làm thay đổi biểu tượng. Nó có thể kéo theo:
- Hồi HP hoặc mất HP.
- Thay đổi SP.
- Ngắt hoạt ảnh đang thi triển tuyệt kỹ.
- Kết thúc một lần thi triển.
- Di chuyển vị trí.
- Tiến hóa hoặc biến đổi trạng thái.
- Phát action né tránh, sát thương hoặc hiệu ứng liên quan.

Vì vậy, khi xây dựng engine, không nên viết logic kiểu “thêm buff thì chỉ lưu một dòng vào bảng buff”. Cần có cơ chế xử lý tác dụng và những sự kiện phát sinh từ buff.

### Khiên và hấp thụ sát thương

Source client có các xử lý liên quan đến một số loại khiên/trạng thái, chẳng hạn khiên lửa, nước, đất, kim và ma pháp. Một số loại có cách phản ứng khác nhau tùy loại đòn đánh hoặc hit đầu tiên.

Nhưng cần phân biệt:
- Ta đã thấy client có logic quản lý/hiển thị những trạng thái này.
- Ta chưa chứng minh được toàn bộ thứ tự tính toán và ưu tiên hấp thụ sát thương ở server.

## 9. Tuyệt kỹ hoạt động như thế nào theo những gì đã quan sát?

Khi gọi `BattleMgr.CastUltimateSkill`, client:
1. Xác định vị trí của quân thi triển.
2. Chuyển vị trí và mục tiêu thành các ID cần gửi.
3. Gửi yêu cầu `skill@cast` (hoặc tiền tố riêng theo chế độ).
4. Chờ phản hồi thành công.
5. Cập nhật trạng thái hiển thị thi triển ở client.

Điều này cho thấy việc bấm nút tuyệt kỹ là một yêu cầu gửi đến hệ thống battle, chứ không phải bằng chứng rằng client tự quyết định toàn bộ sát thương và kết quả tuyệt kỹ.

## 10. Simulation là gì? Có phải game tự đánh ở máy người chơi không?

Trong source, dữ liệu simulation được chuyển sang `BattleSimMgr`, tách khỏi đường tiếp nhận battle thông thường.

Những gì đã xác nhận:
- Có chế độ kiểm thử dạng `WHEEL` và `SOLO`.
- Có yêu cầu kiểm thử được gửi lên server.
- Có chế độ kiểm thử nâng cao gửi thêm tham số.
- Khi xem một trận simulation, hệ thống có thể ủy quyền cho luồng phát lại battle thông thường hoặc file replay.

Vì vậy, không nên nhìn thấy chữ “simulation” rồi kết luận ngay rằng client tự tính toàn bộ trận đấu. Phần manager đã kiểm tra chủ yếu điều phối giao diện/kiểm thử và gửi yêu cầu. Muốn biết phép tính thực sự nằm ở đâu phải tiếp tục kiểm tra server hoặc các module simulator còn lại.

## 11. Đội hình và vị trí tướng

Source cấu hình hai hệ tọa độ:

- Lưới chuẩn: 5 hàng × 5 cột cho mỗi phe.
- Một hệ ID rút gọn: 3 × 3 cho mỗi phe, sau đó có thể chuyển sang vị trí chuẩn.

Phe phòng thủ có độ lệch ID riêng để phân biệt với phe tấn công.

Điều này có nghĩa:
- ID vị trí gửi qua một số payload có thể là dạng rút gọn.
- Client chuyển nó thành vị trí chuẩn để tìm đúng ô trên chiến trường.
- Không nên nhầm ID vị trí rút gọn với tọa độ lưới đầy đủ.

Nếu tự xây dựng webgame, nên có một module quản lý vị trí thống nhất, thay vì rải phép cộng/trừ ID ở nhiều nơi.

## 12. Dữ liệu tướng: có nhiều loại ID, đừng gộp làm một

Phần cấu hình tướng có hai mục đích khác nhau:

### 12.1. Dữ liệu thông tin tướng

Bảng `ConfigData_hero` có các trường như:
- ID bản ghi.
- ID nhân vật/tướng (`champ_id`).
- Hình ảnh.
- Số sao.
- Tư chất.
- Vai trò.
- Quốc gia.
- Tên và mô tả dạng khóa localization.

Một tướng có thể có nhiều bản ghi theo cấp sao. Ví dụ trong dữ liệu đã kiểm tra, `champ_id = 1` có bảy bản ghi tương ứng các mức sao 1 đến 7.

Do đó:
- `champ_id` đại diện cho nhóm/nhân vật tướng.
- `id` là ID của một bản ghi/biến thể trong bảng.
- Không được mặc định hai ID này giống nhau.

### 12.2. Dữ liệu hiển thị tướng

`HeroConfig.lua` chứa thông tin để client biết:
- Dùng hình nào.
- Đặt hình ở vị trí nào.
- Phóng to/thu nhỏ bao nhiêu.
- Có lật hình không.
- Dùng hiệu ứng hoặc âm thanh nào.

Đây là dữ liệu hiển thị, không phải chỉ số chiến đấu.

Ví dụ: một tướng có tỷ lệ ảnh lớn hơn không có nghĩa tướng đó mạnh hơn.

### 12.3. ID sau tiến hóa

Bảng tiến hóa có các quan hệ như:

```text
2 -> 502 -> 802
```

Hàm `HeroConfig.CheckChampId` có thể lần ngược từ ID đã tiến hóa về ID ban đầu để tìm dữ liệu hiển thị.

Vì vậy, khi xây dựng hệ thống mới, cần giữ:
- ID thực tế của tướng mà người chơi sở hữu.
- ID chuẩn hóa dùng để tra cứu ảnh và cấu hình hiển thị.

Không được vì cần lấy ảnh mà ghi đè ID thực tế của tướng đã tiến hóa.

## 13. Các bảng cấu hình khác dùng để làm gì?

Nhánh cấu hình CN có nhiều file, mỗi file thường phục vụ một nhóm dữ liệu riêng.

| File/bảng | Hiểu đơn giản |
|---|---|
| `ConfigData_hero.lua` | Danh sách dữ liệu tướng |
| `ConfigData_hero_evolution.lua` | Quan hệ ID tướng trước/sau tiến hóa |
| `ConfigData_hero_recruitment.lua` | Dữ liệu liên quan đến danh sách chiêu mộ |
| `ConfigData_skill_evolution.lua` | Quan hệ ID kỹ năng trước/sau thay đổi |
| `ConfigData_soldier.lua` | Loại binh chủng và tên animation |
| `ConfigData_experience.lua` | Dữ liệu kinh nghiệm và phần thưởng theo cấp |
| `ConfigData_treasure_lvlup.lua` | Dữ liệu kinh nghiệm nâng cấp bảo vật |
| `ConfigData_troop_buff.lua` | Thông tin danh mục buff cấp troop |
| `ConfigData_decoration_up_lv.lua` | Dữ liệu cấp/phẩm chất trang sức |
| `ConfigData_jl_exp.lua` | Bảng kinh nghiệm của một hệ thống viết tắt là jl; ý nghĩa chính xác chưa rõ |
| `ConfigData_c.lua` | Bảng tham số tổng quát; phải tìm code sử dụng mới hiểu từng dòng |

Lưu ý: biết tên bảng và trường dữ liệu chưa có nghĩa là đã hiểu hết quy tắc game. Muốn biết một giá trị thực sự tác động thế nào, phải tìm đoạn code đọc và sử dụng giá trị đó.

## 14. Những gì chúng ta đã biết và chưa biết

### Đã biết từ source client đã kiểm tra

- Client nhận snapshot, dữ liệu round và dữ liệu kết thúc trận.
- Scheduler kiểm tra thứ tự thông điệp và xếp round vào hàng đợi.
- Một round đang chạy có danh sách action.
- Action có thể chứa action con.
- Các action trong cùng nhóm được khởi chạy đồng thời trong cơ chế phát lại.
- Client đọc dữ liệu sát thương từ payload để trình bày.
- Buff có nhiều loại command và có thể kích hoạt action khác.
- Có hệ thống tọa độ đội hình 5×5 và ID rút gọn 3×3.
- Có các bảng cấu hình tướng, tiến hóa và tiến trình.

### Chưa thể kết luận

- Công thức sát thương chính xác.
- Thứ tự tốc độ/initiative và cách phá hòa.
- Quy tắc chọn mục tiêu đầy đủ.
- Quy tắc bỏ lượt khi choáng, câm lặng hoặc hỗn loạn.
- Toàn bộ thời hạn, cộng dồn và ưu tiên của buff.
- Nơi thực sự tính kết quả của mọi loại simulation.
- Ý nghĩa chính xác của một số enum và tham số trong bảng config.

Đừng xem “chưa tìm thấy trong source client” là “game không có chức năng đó”. Có thể logic nằm ở server, ở file chưa được đưa vào repository hoặc ở dữ liệu runtime chưa thu thập.

## 15. Nếu muốn xây dựng lại game, nên hiểu và triển khai theo hướng nào?

Một cách tổ chức hợp lý là chia thành các phần riêng:

1. **Dữ liệu cấu hình:** tướng, kỹ năng, buff, binh chủng, vật phẩm và tiến trình.
2. **Trạng thái trận đấu:** hai phe, các đơn vị, vị trí, HP, SP và buff đang có.
3. **Bộ xử lý chiến đấu:** nơi xác định hành động, mục tiêu, sát thương, hồi phục và kết quả.
4. **Battle log/action:** ghi lại những gì đã xảy ra dưới dạng dữ liệu có thứ tự và có quan hệ cha-con.
5. **Bộ phát lại:** đọc battle log để hiển thị hoạt ảnh, số sát thương, buff và trạng thái.
6. **Giao diện:** thanh HP, thông tin tướng, nút kỹ năng, tốc độ trận đấu và màn hình kết quả.
7. **Simulation/test:** công cụ chạy nhiều trận hoặc kiểm thử đội hình, tách khỏi giao diện trận chiến thông thường.

Điều cần tránh là trộn tất cả vào một hàm lớn. Ví dụ, hàm hiển thị hoạt ảnh không nên đồng thời là nơi quyết định công thức sát thương chính thức.

### Ví dụ kiến trúc dễ hình dung

```text
Cấu hình tướng / kỹ năng / buff
              |
              v
       Trạng thái trận đấu
              |
              v
       Bộ xử lý chiến đấu
              |
              v
        Battle Log / Actions
              |
              v
        Bộ phát lại trận đấu
              |
              v
       Giao diện người chơi
```

Đây là kiến trúc gợi ý cho dự án tái triển khai, không phải khẳng định rằng server gốc CTXD được viết đúng theo sơ đồ này.

## 16. Cách đọc source khi muốn tìm hiểu sâu hơn

Khi mở một file, hãy tự hỏi bốn câu:

1. File này nhận dữ liệu gì?
2. Nó thay đổi trạng thái nào?
3. Nó gọi file/hàm nào tiếp theo?
4. Nó đang quyết định kết quả game hay chỉ hiển thị kết quả?

Ví dụ:
- Nếu thấy hàm lấy `hp` từ payload rồi hiện số sát thương, nhiều khả năng đó là phần phát lại.
- Nếu thấy hàm so sánh công kích/phòng thủ rồi tính ra sát thương mới, đó có thể là một phần logic tính toán; vẫn phải kiểm tra nơi gọi và thẩm quyền của nó.
- Nếu thấy một bảng có `skill_id` và `new_skill_id`, ta mới biết quan hệ ID, chưa biết điều kiện và chi phí đổi kỹ năng.

Khi ghi nhận kết quả, luôn phân biệt ba mức:

- **ĐÃ XÁC NHẬN:** nhìn thấy trực tiếp trong code hoặc dữ liệu.
- **SUY LUẬN:** cách giải thích hợp lý nhưng chưa đủ bằng chứng.
- **CHƯA RÕ:** cần file khác, dữ liệu runtime hoặc source server.

## 17. Từ điển tên kỹ thuật thường gặp

| Tên | Nghĩa dễ nhớ |
|---|---|
| `BattleMgr` | Quản lý việc tiếp nhận và gửi yêu cầu battle |
| `BattleScheduler` | Điều phối thứ tự xử lý round |
| `RoundFactory` | Tạo đối tượng round phù hợp |
| `RoundBattleRunning` | Xử lý round đang diễn ra |
| `ActFactory` | Tạo đối tượng action |
| `ActBase` | Lớp nền chung của action |
| `ActGroup` | Nhóm các action được phát cùng đợt |
| `ActPlayerFactory` | Chọn lớp phát lại action |
| `PlayerBase` | Lớp nền chung cho phần thực hiện action |
| `BattleSimMgr` | Điều phối giao diện/chức năng kiểm thử simulation |
| `Battle` | Dữ liệu trạng thái tổng thể của trận |
| `Troop` | Một đơn vị/tướng tham gia trận |
| `Buff` | Một hiệu ứng gắn lên đơn vị |
| `BuffCmd` | Một lệnh/tác dụng cấu thành buff |
| `HeroConfig` | Cấu hình hiển thị và tra cứu thông tin tướng |

## 18. Tài liệu nên đọc cùng

- [Đặc tả kỹ thuật tiếng Việt](BATTLE_ENGINE_SPEC.vi.md): bản dịch sát nội dung kỹ thuật, dùng khi cần tên hàm, trường và bằng chứng cụ thể.
- [Đặc tả kỹ thuật tiếng Anh gốc](BATTLE_ENGINE_SPEC.md): bản gốc để đối chiếu thuật ngữ.
- Các file Lua trong `battle/` và `config/common/`: bằng chứng trực tiếp để kiểm tra lại từng kết luận.

---

**Tóm lại:** Hãy hình dung source battle client như một hệ thống nhận kịch bản trận đấu rồi tổ chức phát lại kịch bản đó. Nó cho ta hiểu rất rõ cách client tiếp nhận round, nhóm action, hiển thị sát thương và quản lý nhiều trạng thái buff. Nhưng để tái tạo chính xác toàn bộ game, vẫn phải tìm được hoặc kiểm chứng thêm phần quyết định kết quả chiến đấu, các quy tắc chỉ số và những dữ liệu cấu hình còn thiếu.


## 19. Lớp truy cập cấu hình: dữ liệu được nạp và tra cứu như thế nào?

Đến đây ta đã biết game có nhiều bảng cấu hình như tướng, kinh nghiệm, binh chủng, bảo vật và nhiệm vụ. Nhưng chỉ có file dữ liệu thôi thì chưa đủ: phải có một lớp đứng giữa để nạp các bảng và giúp những phần khác của game tra cứu chúng.

Trong source, lớp đó là `Config`.

### 19.1. ConfigData và Config là hai vai trò khác nhau

Có thể hình dung:

- `ConfigData` là nơi tập hợp các bảng dữ liệu đã được nạp.
- `Config` là lớp cung cấp cách truy cập những bảng đó.
- Các màn hình/chức năng game gọi `Config.GetData(...)` để lấy bảng cần dùng.

Khi khởi tạo, `Config.lua` yêu cầu module tổng hợp `ConfigData`, rồi gán nó vào `Config.xml`. Tên `xml` ở đây là tên biến trong code; không có nghĩa tất cả dữ liệu trong registry đều là XML.

### 19.2. Hai cách tra cứu đã xác nhận

- `Config.GetData(key)` lấy thẳng bảng theo tên khóa, chẳng hạn bảng `hero`.
- `Config.GetDataWithId(key, id)` duyệt bảng rồi dựng một bảng tra cứu mới, dùng giá trị của trường được chọn làm khóa.

Ví dụ về mặt ý tưởng: thay vì mỗi lần phải duyệt toàn bộ danh sách tướng để tìm `id = 100`, code có thể dựng một bảng dạng `lookup[100]` trỏ đến bản ghi tướng tương ứng.

Có hai điểm kỹ thuật cần nhớ:

1. `Config.Init()` giữ sẵn hai bảng tra cứu tướng theo `id` và `champ_id`.
2. Những lần gọi `GetDataWithId` khác tự dựng bảng tra cứu mới; không có cache index tổng quát trong chính cách triển khai đã kiểm tra.

### 19.3. Một rủi ro trong cách triển khai gốc

Nếu hai hàng có cùng khóa, hàng được duyệt sau sẽ ghi đè hàng trước. Nếu bảng bị thiếu hoặc rỗng, code có thể lỗi khi truy cập hàng đầu tiên.

Đây là hành vi đã thấy trong client, không phải cách nên sao chép vào dự án mới. Với Hoa Linh, nên kiểm tra dữ liệu trước khi phát hành và từ chối publish khi khóa chính bị trùng hoặc dữ liệu bắt buộc bị thiếu.

## 20. Các bảng cấu hình thực sự được chức năng nào sử dụng?

Tìm tên một bảng mới chỉ cho biết bảng đó tồn tại. Tìm được nơi code gọi bảng mới giúp ta hiểu nó phục vụ chức năng nào.

Các tham chiếu đã tìm thấy trong source cho thấy:

| Bảng | Nơi sử dụng đã xác nhận | Có thể hiểu đơn giản |
|---|---|---|
| `skill_evolution` | `BattleHelper.lua` | Xử lý ánh xạ ID kỹ năng |
| `jl_exp` | `TabEquipRefine.lua` | Giao diện tinh luyện trang bị |
| `treasure_lvlup` | `TabTreasureStrength.lua` | Kinh nghiệm cường hóa bảo vật |
| `experience` | `HeroLvUpgradeView.lua` | Dữ liệu tăng cấp tướng |
| `soldier` | Tab thuộc tính tướng, quản lý quân đội thế giới và PvE | Danh mục/định nghĩa binh chủng |
| `decoration_up_lv` | `TabSuitsLv.lua` | Tiến trình cấp bộ trang phục/trang sức |
| `c` | `WSendMgr.lua` | Tham số cấu hình tổng quát trong luồng gửi quân |

Điều này giúp chia dữ liệu thành các nhóm chức năng như tiến trình tướng, kỹ năng, quân đội, tinh luyện trang bị, bảo vật và trang phục.

Tuy nhiên, chỉ biết một màn hình đọc bảng nào chưa đủ để kết luận chi phí nâng cấp hoặc công thức gameplay. Muốn biết chính xác, cần đọc toàn bộ hàm sử dụng, các điều kiện liên quan và request gửi lên server.

## 21. Vì sao có nhiều bộ cấu hình khu vực?

Game không nhất thiết dùng một bộ dữ liệu duy nhất cho mọi phiên bản. Source có cơ chế lựa chọn loader theo `ProductLine.UseNation`.

Ví dụ, các channel 411/412 đặt khu vực là Việt Nam và chọn loader VN. Channel 701 không đặt khu vực trong nhánh riêng nên rơi vào nhánh mặc định CN. Đây là lý do cơ sở phân tích hiện tại chọn bộ cấu hình CN cho APK channel 701.

Điểm cần phân biệt:

- **Khu vực dữ liệu:** chọn bộ bảng Lua nào, chẳng hạn CN, VN, HK hoặc JP.
- **Product/server routing:** ánh xạ build channel sang product ID và host máy chủ.
- Hai việc này có liên quan qua build channel nhưng không phải cùng một chức năng.

Loader CN tập hợp 36 module dữ liệu, từ tướng/chiến đấu, tiến trình/trang bị, vật phẩm/kinh tế, nhiệm vụ, bản đồ thế giới cho đến tài nguyên hiển thị. Việc loader khai báo và repository có đủ 36 module xác nhận rằng các file phụ thuộc đó hiện diện; nó không tự động chứng minh mọi trường trong các bảng đã được hiểu đầy đủ.

## 22. Còn một luồng dữ liệu khác: XML StaticData

Ngoài các bảng Lua đi qua `ConfigData` và `Config`, source còn có `StaticData.lua` để nạp dữ liệu XML từ `Data/Game/Config/`.

Cơ chế này hoạt động theo kiểu lazy-load:

1. Một chức năng yêu cầu một file XML.
2. `GetStaticData(file)` tải và phân tích file đó nếu chưa được nạp.
3. Kết quả được lưu trong `StaticData.xml[file]` để dùng lại.
4. Thuộc tính của từng dòng XML được giữ dưới dạng chuỗi.

Vì vậy, khi kiểm kê dữ liệu để xây dựng lại game, không nên chỉ tìm các file Lua. Cần kiểm kê riêng cả hai nguồn:

- Bảng Lua: `ConfigData` / `Config`.
- Bảng XML tĩnh: `StaticData`.

### Gợi ý tổ chức cho Hoa Linh

Nên tách cấu hình theo các khái niệm độc lập: môi trường triển khai, khu vực/nội dung, bảng cân bằng gameplay, dữ liệu tĩnh và metadata hiển thị. Không nên dùng một biến channel duy nhất để trộn tất cả các quyết định này.

Endpoint và thông tin xác thực phải thuộc cấu hình triển khai bảo mật, không phải bảng cân bằng game. Mỗi gói cấu hình được phát hành nên có version, khu vực, phiên bản game tương thích, checksum và trạng thái kích hoạt.

Các đề xuất này là hướng thiết kế cho Hoa Linh, không phải khẳng định kiến trúc nội bộ server CTXD được triển khai như vậy.


## 23. Mở khóa, cửa hàng và nhiệm vụ: phần nào do server quyết định?

Các consumer mới cho thấy ba nhóm chức năng này có điểm chung: client hiển thị và đồng bộ trạng thái, nhưng không nên được xem là nơi có quyền quyết định cuối cùng.

### Mở khóa tính năng

Client tải danh mục chức năng tĩnh từ bảng `func`, nhưng danh sách chức năng người chơi đã mở khóa được nhận riêng từ server. Khi có push mở khóa, client thêm ID vào danh sách cục bộ và cập nhật giao diện.

Trường `conditions` chỉ được dùng làm nội dung giải thích khi tính năng bị khóa; không thấy client phân tích nó thành công thức mở khóa. Vì thế, Hoa Linh cần lưu định nghĩa chức năng, quy tắc mở khóa và quyền mở khóa của người chơi thành các phần riêng.

### Cửa hàng

Client chọn danh mục, tải danh sách, kiểm tra sơ bộ số dư/lượt mua, gửi request mua với `storeId` và `num`, rồi cập nhật giao diện sau khi nhận trạng thái thành công.

Bảng cửa hàng tĩnh có 272 hàng. Descriptor phần thưởng, chi phí và giới hạn được mã hóa trong chuỗi. Cần phân biệt bảng offer tĩnh với dữ liệu mua hàng và số dư thực tế của người chơi.

Các kiểm tra phía client chỉ giúp trải nghiệm mượt hơn. Server vẫn phải kiểm tra lại giá, điều kiện, giới hạn, số lượng, tiền tệ và phần thưởng trong giao dịch nguyên tử.

### Nhiệm vụ

Có hai enum khác nhau:

- Loại danh sách nhiệm vụ của người chơi: 3 (chính), 4 (thành tựu), 5 (hằng ngày), 10 (nhánh).
- Loại trong bảng cấu hình task: 3, 4, 7, 14.

Không được nhầm chúng. Task type 14 được một manager riêng sử dụng cho nhiệm vụ hướng dẫn thế giới. Client nhận danh sách, push tiến độ, push trạng thái và yêu cầu nhận thưởng qua các endpoint riêng.

Nhiệm vụ quốc gia và liên server còn có namespace request/push riêng. Điều đó cho thấy chúng nên được quản lý như domain server riêng, không chỉ là một loại nhiệm vụ UI khác.

### Hướng thiết kế cho game server

1. Tách định nghĩa chức năng khỏi quyền mở khóa của từng người chơi.
2. Tách định nghĩa nhiệm vụ khỏi instance, tiến độ, chuyển tiếp và nhận thưởng.
3. Tách nhiệm vụ thường khỏi hoạt động quốc gia/liên server.
4. Ghi nhận mua hàng và nhận thưởng bằng transaction idempotent gắn với ledger tiền tệ/inventory.
5. Dùng API có kiểu dữ liệu và version rõ ràng; không sao chép nguyên trạng giao thức client cũ.

### Giới hạn bằng chứng

Các phân tích này xác nhận hành vi client và cấu trúc request/push quan sát được. Chúng chưa chứng minh cách server tính điểm hoạt động quốc gia, xử lý cạnh tranh mua hàng, quyết định điều kiện đủ tư cách hay thực thi giao dịch. Muốn kết luận các phần đó cần handler/server source hoặc dữ liệu runtime tương ứng.

---

- 2026-12-15: Bổ sung phần giải thích consumer mở khóa, cửa hàng, nhiệm vụ và hoạt động quốc gia/liên server theo mục 23 của đặc tả.
