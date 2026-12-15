# Hướng dẫn dễ hiểu: Quản lý cấu hình và Admin

Tài liệu này giải thích `CONFIGURATION_ADMIN_SPEC.vi.md` theo cách dễ hình dung hơn. Mục tiêu không phải chỉ dịch tên các bảng, mà là giúp hiểu dữ liệu nào đang được quản lý, Admin cần làm gì và vì sao hệ thống phải có những lớp kiểm soát nhất định.

> **Cách đọc bằng chứng:** “Đã xác nhận” nghĩa là có dấu vết trực tiếp trong source/dữ liệu đã kiểm tra. “Suy luận” là cách hiểu hợp lý nhưng chưa được code tiêu thụ chứng minh hoàn toàn. “Chưa rõ” là phần cần kiểm tra thêm, không nên tự đặt quy tắc.

---

## 1. Tài liệu này đang giải quyết vấn đề gì?

Một game có rất nhiều dữ liệu thay đổi theo nội dung và vận hành:

- Tướng nào tồn tại, mỗi tướng có những cấp sao/biến thể nào?
- Chức năng nào xuất hiện trên giao diện, chức năng nào bị ẩn?
- Cửa hàng đang bán gói nào, giá bao nhiêu, người chơi được mua mấy lần?
- Nhiệm vụ nào nối tiếp nhiệm vụ nào?

Nếu mỗi lần muốn sửa các dữ liệu này đều phải sửa code hoặc thao tác trực tiếp trên database, việc vận hành sẽ khó kiểm soát. Vì vậy Hoa Linh cần một hệ thống Admin để quản lý cấu hình có quy trình.

Tài liệu hiện tại khảo sát dữ liệu client CTXD làm nguồn tham chiếu, sau đó đề xuất cách thiết kế an toàn hơn cho Hoa Linh. **Không được hiểu rằng server CTXD đã triển khai đúng kiến trúc đề xuất này.**

## 2. Bốn nhóm dữ liệu chính

<box>
  <title size="lg">Bốn domain cấu hình</title>
  <box border radius="lg" padding={3} gap={1}>
    **1. Tướng (Hero)**

    Một nhân vật có thể có nhiều hàng cấu hình tương ứng các biến thể/cấp sao. Admin cần quản lý tướng gốc và từng biến thể.
  </box>
  <box border radius="lg" padding={3} gap={1}>
    **2. Chức năng (Function)**

    Quản lý tên, mô tả, icon, trạng thái hiển thị và chính sách mở khóa. Hiển thị và mở khóa là hai việc khác nhau.
  </box>
  <box border radius="lg" padding={3} gap={1}>
    **3. Cửa hàng (Store)**

    Quản lý sản phẩm, phần thưởng nhận được, giá phải trả và điều kiện/giới hạn mua.
  </box>
  <box border radius="lg" padding={3} gap={1}>
    **4. Nhiệm vụ (Task)**

    Quản lý nội dung nhiệm vụ, loại nhiệm vụ, nhiệm vụ tiếp theo và đích điều hướng trong client.
  </box>
</box>

Bộ dữ liệu CN đã khảo sát có 1.090 hàng tướng, 78 hàng chức năng, 272 hàng cửa hàng và 757 hàng nhiệm vụ. Đây là số liệu của bộ dữ liệu tham chiếu, không phải số lượng bắt buộc cho Hoa Linh.

## 3. Hiểu đúng cấu trúc tướng: một tướng có nhiều biến thể

Đây là điểm quan trọng nhất của domain Hero.

Trong bảng `hero` có hai trường định danh:

- `champ_id`: định danh nhân vật/tướng ở cấp khái niệm.
- `id`: định danh của một hàng cấu hình cụ thể, tức một biến thể.

Ví dụ Chân Cơ có `champ_id=1`, nhưng có nhiều hàng `id` khác nhau cho các mức sao từ 1 đến 7.

Có thể hình dung dữ liệu như sau:

```text
Tướng Chân Cơ (champ_id = 1)
├── Biến thể sao 1 (id riêng)
├── Biến thể sao 2 (id riêng)
├── Biến thể sao 3 (id riêng)
├── ...
└── Biến thể sao 7 (id riêng)
```

Vì vậy nếu Admin chỉ có một màn hình “thêm/sửa tướng” và mỗi tướng chỉ được lưu một dòng, thiết kế đó sẽ làm mất mô hình biến thể.

Ngoài ra còn có:

- `hero_evolution`: ánh xạ từ tướng/biến thể nguồn sang ID mới sau tiến hóa.
- `hero_recruitment`: liên kết tướng với cấu hình/bể chiêu mộ.

Hai bảng này là quan hệ bổ sung, không thay thế định danh chính của tướng.

**Điều chưa được phép tự kết luận:** các mã số `role`, `nation`, `aptitude`, `sex` chưa có đủ bằng chứng để gán nhãn ý nghĩa. Admin nên lưu mã và quản lý từ điển enum riêng; chỉ hiển thị nhãn đã được xác minh.

## 4. Danh mục chức năng không đồng nghĩa với hệ thống mở khóa

Bảng `func` chứa các trường như:

- `func_id`: mã chức năng.
- `func_name`, `func_desc`: khóa tên và mô tả.
- `pic`: tài nguyên icon.
- `show`: cờ hiển thị.
- `conditions`: một giá trị trông giống khóa bản địa hóa.

Điểm dễ nhầm là `conditions`. Chỉ vì tên trường là “conditions” không có nghĩa đây chắc chắn là biểu thức điều kiện mở khóa. Trong dữ liệu đã xem, giá trị có dạng khóa như `fromserver_func_10001`. Code tiêu thụ đầy đủ vẫn cần được kiểm tra.

Khi thiết kế Admin Hoa Linh, nên chia thành ba phần riêng:

1. **Thông tin chức năng:** mã, tên, mô tả, icon.
2. **Hiển thị:** có hiện trong menu/lối tắt/hướng dẫn hay không.
3. **Mở khóa:** server kiểm tra điều kiện nào để người chơi sử dụng được.

Ví dụ, một tính năng có thể được định nghĩa trong danh mục nhưng chưa hiển thị cho người chơi; hoặc được hiển thị nhưng đang khóa cho đến khi người chơi đạt cấp độ yêu cầu. Không nên gộp hai trạng thái này thành một công tắc duy nhất.

Điều kiện mở khóa nên là các loại điều kiện có cấu trúc, ví dụ “đạt cấp 20” hoặc “hoàn thành nhiệm vụ X”, thay vì cho Admin nhập một đoạn Lua tùy ý.

## 5. Cửa hàng: descriptor chuỗi thực chất là một giao thức

Các trường `items`, `cost` và `limit` trong dữ liệu CTXD không phải câu văn thông thường. Chúng là chuỗi được ghép theo quy ước.

Ví dụ:

- `item,1021,5`: có vẻ mô tả một loại tài nguyên/vật phẩm, ID và số lượng.
- `diamond,10`: mô tả chi phí bằng kim cương.
- `playerLevel,48`: mô tả điều kiện cấp người chơi.
- `kindom,1;canBuyToken,3`: có vẻ chứa nhiều điều kiện giới hạn nối bằng dấu chấm phẩy.

Nhưng phải nhớ: ví dụ trên chỉ cho thấy hình dạng dữ liệu. Số lượng tham số và ý nghĩa thực tế phải được truy vết trong code xử lý mua hàng.

### Vì sao không nên lưu nguyên chuỗi này trong database Hoa Linh?

Nếu lưu `items = "item,1021,5"`, backend phải liên tục tách chuỗi, đoán tham số và kiểm tra lỗi định dạng. Khi có nhiều loại tài nguyên, quy tắc sẽ nhanh chóng phức tạp.

Thay vào đó, nên lưu thành các trường có kiểu dữ liệu:

| Thành phần | Ví dụ dữ liệu chuẩn hóa |
|---|---|
| Loại phần thưởng | `item` |
| ID tài nguyên | `1021` |
| Số lượng | `5` |
| Loại tiền tệ | `diamond` |
| Giá | `10` |
| Điều kiện giới hạn | Loại điều kiện + giá trị + chính sách reset |

Nếu client cũ cần chuỗi descriptor, backend có thể chuyển đổi sang định dạng tương thích ở lớp adapter. Database của Hoa Linh vẫn nên dùng dữ liệu chuẩn hóa.

### Quy tắc bảo mật quan trọng nhất của cửa hàng

Client chỉ có nhiệm vụ hiển thị gói bán. Client không được quyết định giá thật hoặc tự xác nhận đã mua thành công.

Khi người chơi mua, server phải tự kiểm tra trong một giao dịch nguyên tử:

1. Gói bán còn hiệu lực không?
2. Người chơi có đủ điều kiện không?
3. Đã vượt giới hạn mua chưa?
4. Số dư có đủ không?
5. Có thể trừ tiền và trao đúng phần thưởng không?

Việc trừ tiền và ghi nhận phần thưởng phải cùng thành công hoặc cùng thất bại. Không được xảy ra tình trạng đã trừ tiền nhưng không nhận phần thưởng, hoặc nhận thưởng mà không bị trừ tiền.

## 6. Nhiệm vụ: liên kết nhiệm vụ chưa phải toàn bộ logic nhiệm vụ

Bảng `task` có các trường đáng chú ý:

- `id`: mã nhiệm vụ.
- `type`, `sub_type`: phân loại nhiệm vụ.
- `intro`, `name`: khóa nội dung bản địa hóa.
- `next_task_id`: tham chiếu nhiệm vụ tiếp theo.
- `access`: thông tin có vẻ dùng để điều hướng client đến màn hình/chức năng.

`next_task_id` có thể dùng để dựng quan hệ nhiệm vụ. Ví dụ:

```text
Nhiệm vụ A
   |
   v
Nhiệm vụ B
   |
   v
Nhiệm vụ C
```

Tuy nhiên, không nên mặc định tất cả chuỗi đều tuyến tính. Có thể có nhánh, điều kiện chuyển tiếp hoặc các quan hệ khác cần xác minh qua task manager và server.

Admin vì thế cần màn hình dạng đồ thị/chuỗi để dễ thấy:

- Nhiệm vụ nào trỏ đến nhiệm vụ nào?
- Có trỏ đến ID không tồn tại không?
- Có nhiệm vụ tự trỏ vào chính nó không?
- Có chu trình khiến người chơi mắc kẹt không?
- Có nhiệm vụ không thể đi tới từ chuỗi nào không?

Trường `access` cũng cần thận trọng. Nó có vẻ là metadata điều hướng như tên scene/manager phía client, không phải điều kiện hoàn thành. Không được lấy chuỗi này rồi gọi trực tiếp như tên hàm trên server.

Bảng hiện tại chưa cho thấy đầy đủ điều kiện hoàn thành và phần thưởng. Không nên tự thêm các quy tắc này chỉ dựa vào nội dung mô tả nhiệm vụ.

## 7. Vì sao cần mô hình dữ liệu chuẩn hóa?

Các bảng CTXD là dữ liệu nguồn hữu ích để phân tích, nhưng không nhất thiết là schema database tốt cho một hệ thống mới.

Hoa Linh nên tách các khái niệm thành thực thể rõ ràng. Ví dụ, một gói cửa hàng không nên nhét tất cả thông tin vào một trường chuỗi; nên có các bảng riêng cho:

- Gói bán.
- Phần thưởng của gói.
- Giá của gói.
- Các quy tắc giới hạn mua.

Tương tự, nhiệm vụ nên tách định nghĩa nhiệm vụ, quan hệ chuyển tiếp, điều kiện hoàn thành và phần thưởng. Tướng nên tách định nghĩa tướng khỏi biến thể và quy tắc tiến hóa.

Lợi ích là dễ kiểm tra tham chiếu, dễ tìm kiếm, dễ chỉnh sửa, dễ lưu lịch sử và giảm lỗi do chuỗi sai định dạng.

## 8. Config Pack là gì?

Có thể coi một **config pack** là một bộ cấu hình được gom lại thành một phiên bản có thể phát hành.

Ví dụ về mặt khái niệm:

```text
Config Pack: Hoa Linh - CN
├── Hero definitions / variants
├── Function catalog / unlock rules
├── Store offers / prices / limits
├── Task definitions / transitions
├── Localization references
└── Asset references
```

Một pack có thể có khu vực, môi trường, phiên bản game tương thích, trạng thái và checksum.

Khi đã publish, snapshot của release phải bất biến. Nếu cần sửa giá hoặc chỉnh tướng, Admin tạo draft/version mới, không sửa ngược vào bản đã phát hành.

## 9. Quy trình Admin từ lúc sửa đến lúc phát hành

<list connector="solid" marker="number" gap={2}>
  <list-item>
    **Tạo draft**

    Bắt đầu một bản cấu hình nháp. Người chỉnh sửa chưa tác động đến game đang chạy.
  </list-item>
  <list-item>
    **Import hoặc chỉnh sửa dữ liệu**

    Thêm/sửa tướng, chức năng, gói cửa hàng, nhiệm vụ và các quan hệ liên quan.
  </list-item>
  <list-item>
    **Kiểm định tự động**

    Kiểm tra kiểu dữ liệu, ID trùng, tham chiếu bị thiếu, enum không hợp lệ, chu trình nhiệm vụ và lỗi cấu hình cửa hàng.
  </list-item>
  <list-item>
    **Xem trước và mô phỏng**

    Xem dữ liệu sẽ hiển thị ra sao và thử tiến trình với hồ sơ người chơi giả lập.
  </list-item>
  <list-item>
    **Gửi duyệt**

    Editor gửi draft cho Reviewer. Reviewer kiểm tra và có thể phê duyệt hoặc từ chối kèm lý do.
  </list-item>
  <list-item>
    **Publish**

    Publisher kích hoạt một release đã được duyệt. Server tải snapshot có version.
  </list-item>
  <list-item>
    **Theo dõi và rollback**

    Theo dõi lỗi sau phát hành. Nếu có sự cố, kích hoạt lại release cũ thay vì sửa snapshot đã publish.
  </list-item>
</list>

## 10. Năm vai trò Admin

| Vai trò | Quyền chính |
|---|---|
| Viewer | Xem cấu hình và lịch sử phát hành |
| Editor | Tạo/sửa draft, chạy kiểm định |
| Reviewer | Duyệt/từ chối draft, không tự duyệt thay đổi của mình |
| Publisher | Publish release đã duyệt và rollback |
| Super Admin | Quản lý quyền và xử lý khẩn cấp |

Tách vai trò giúp tránh trường hợp một người vừa sửa giá, tự duyệt thay đổi rồi phát hành ngay mà không có kiểm soát độc lập.

Các thay đổi ảnh hưởng đến tiền tệ, gói trả phí, phần thưởng và cân bằng tiến trình nên có yêu cầu phê duyệt nghiêm ngặt hơn.

## 11. Những điều kiện phải đạt trước khi publish

Có thể hiểu release gate như một “cửa kiểm tra cuối”. Chỉ khi vượt qua các điều kiện bắt buộc mới được phát hành.

Ví dụ:

- Không có ID chính bị trùng.
- Các tham chiếu tướng, vật phẩm, tiền tệ, nhiệm vụ đều tồn tại.
- Enum nằm trong danh sách hợp lệ đã version hóa.
- Tài nguyên hình ảnh và khóa bản địa hóa bắt buộc được phân giải.
- Đồ thị tiến hóa và chuỗi nhiệm vụ không có chu trình sai.
- Giá và phần thưởng cửa hàng có dữ liệu hợp lệ.
- Không có code Lua tùy ý được nhúng vào cấu hình.
- Schema tương thích với phiên bản game.
- Snapshot và checksum đã được tạo.

Lỗi ảnh hưởng gameplay phải chặn phát hành. Một số trường mô tả hoặc hình ảnh tùy chọn có thể chỉ tạo cảnh báo nếu chính sách cho phép.

## 12. Kiến trúc runtime: Admin không trực tiếp điều khiển game

Luồng đề xuất:

```text
Admin UI
   |
   v
Admin API ---- kiểm tra quyền
   |
   v
Config Service ---- validate / version / snapshot
   |
   v
Approved Config Release
   |
   v
Game Server ---- tải snapshot bất biến
   |
   v
Client ---- nhận dữ liệu cần để hiển thị
```

Điểm cốt lõi: Admin chỉ sửa draft. Config Service kiểm định và phát hành. Game server sử dụng một phiên bản cấu hình rõ ràng. Client chỉ nhận phần dữ liệu cần thiết.

Server phải tự quyết định các hành vi quan trọng: mở khóa, hoàn thành nhiệm vụ, mua hàng, trừ tiền, trao thưởng và tiến trình tướng. Không tin giá hoặc kết quả do client tự gửi.

Khi phát hành, các instance game server phải chuyển sang cùng một version hoặc tiếp tục dùng version cũ. Không để một phần server dùng cấu hình mới còn phần khác dùng cấu hình cũ mà không có cơ chế tương thích.

Mỗi giao dịch người chơi cũng nên ghi lại version cấu hình đã dùng, để khi điều tra sự cố có thể biết quyết định đó được đưa ra theo bộ dữ liệu nào.

## 13. Những phần chưa thể kết luận từ source hiện tại

Các nội dung sau cần tiếp tục điều tra trước khi triển khai chi tiết:

1. Ý nghĩa thực tế của enum trong `func`, `store` và `task`.
2. Logic hiển thị và mở khóa trong `FunctionNewMgr.lua`, `UnLockMgr.lua`, `UIPowerAccess.lua`.
3. Ý nghĩa chính xác của `times`, các mã `store.type` và descriptor giới hạn mua.
4. Điều kiện hoàn thành, phần thưởng và phân nhánh nhiệm vụ ở task manager/server.
5. Nội dung thật của các khóa bản địa hóa `fromserver_hero_*`, `fromserver_func_*`, `fromserver_task_*`.
6. Quan hệ giữa gói cửa hàng với danh mục vật phẩm/tiền tệ.
7. Schema và độ ổn định ID giữa các bộ cấu hình khu vực.

Không nên biến suy đoán thành quy tắc production. Mỗi mục cần có bằng chứng từ code tiêu thụ hoặc quyết định thiết kế riêng của Hoa Linh.

## 14. Thứ tự triển khai hợp lý

Tài liệu đề xuất làm nền tảng cấu hình và Admin trước, rồi mới phát triển từng màn hình nghiệp vụ.

Một trình tự hợp lý:

1. Config pack, version, draft và snapshot.
2. Phân quyền Admin, audit log và approval.
3. Bộ kiểm định schema/tham chiếu và cơ chế publish/rollback.
4. Danh mục tướng và biến thể.
5. Danh mục chức năng và chính sách mở khóa.
6. Gói cửa hàng, giá, phần thưởng và giới hạn.
7. Nhiệm vụ, chuỗi nhiệm vụ, điều kiện và phần thưởng sau khi đã truy vết đủ.

Lý do: nếu chưa có versioning, validation, approval và rollback, các màn hình CRUD có thể sửa được dữ liệu nhưng chưa đủ an toàn để vận hành game thật.

---

## Từ điển nhanh

| Thuật ngữ | Hiểu đơn giản |
|---|---|
| Config | Dữ liệu cấu hình điều khiển nội dung/hành vi |
| Config pack | Một bộ cấu hình được gom và quản lý theo version |
| Draft | Bản nháp chưa phát hành |
| Release | Phiên bản cấu hình đã được phát hành |
| Snapshot | Ảnh chụp bất biến của dữ liệu tại một version |
| Schema | Quy định cấu trúc và kiểu dữ liệu |
| Enum | Trường chỉ được nhận một trong các mã quy định |
| Descriptor | Chuỗi mã hóa nhiều thông tin theo quy ước |
| Referential integrity | Đảm bảo ID được tham chiếu thực sự tồn tại |
| Audit log | Nhật ký ai đã làm gì, vào lúc nào |
| Rollback | Quay lại một phiên bản đã phát hành trước đó |
| Server-authoritative | Server là nơi quyết định kết quả cuối cùng |

## Tài liệu liên quan

- [Đặc tả kỹ thuật tiếng Việt](./CONFIGURATION_ADMIN_SPEC.vi.md)
- [Đặc tả nguồn tiếng Anh](./CONFIGURATION_ADMIN_SPEC.md)

---

- 2026-12-15: Tạo guide tiếng Việt dựa trên đặc tả quản lý cấu hình và Admin; giải thích mô hình tướng, chức năng, cửa hàng, nhiệm vụ, quy trình phát hành và ranh giới bảo mật.


## 15. Đã truy vết sâu hơn: cấu hình tĩnh khác với trạng thái người chơi

Các module client mới được kiểm tra cho thấy một điểm rất quan trọng: bảng cấu hình chỉ mô tả chức năng/nhiệm vụ/offer, còn trạng thái thực tế của từng người chơi phần lớn đến từ server.

### Mở khóa tính năng

- Bảng `func` là danh mục metadata: ID, tên, mô tả, icon và cờ hiển thị.
- Danh sách tính năng người chơi đã mở khóa được nạp riêng từ server.
- `conditions` là nội dung giải thích hiển thị khi tính năng bị khóa, không phải biểu thức điều kiện được client thực thi.
- Việc có hiện thông báo mở khóa hay không là chính sách UI riêng, không đồng nghĩa với việc cấp quyền mở khóa.

Vì vậy, hệ thống mới cần tách **định nghĩa tính năng**, **quy tắc mở khóa**, **quyền mở khóa của từng người chơi** và **thông báo UI**.

### Nhiệm vụ

Client có nhiều khái niệm task không cùng một enum:

- Bảng cấu hình task có type 3/4/7/14.
- Danh sách nhiệm vụ người chơi có type 3/4/5/10.
- Trạng thái task người chơi có các giá trị 1–4.
- Task type 14 được một manager riêng sử dụng cho luồng hướng dẫn thế giới.

Đừng gộp các loại này thành một trường enum. Cũng cần tách định nghĩa nhiệm vụ, tiến độ của người chơi, mục tiêu con, chuyển tiếp và việc nhận thưởng. Nhiệm vụ quốc gia/liên server cần domain riêng vì có lịch, phạm vi và trạng thái do server quản lý.

### Cửa hàng: nhiều tầng logic hơn một danh sách sản phẩm

Cửa hàng có ba lớp cần phân biệt:

1. Điểm vào cửa hàng mà người chơi mở.
2. Danh mục/tab được hiển thị sau khi áp dụng điều kiện.
3. Chế độ trình bày: tiêu chuẩn, dialog hoặc mystery/hero-star.

Một số danh mục có chọn số lượng; một số dùng view đặc biệt; điều kiện ngày server và tính năng có thể bổ sung tab. Không nên suy ra toàn bộ hành vi chỉ từ ID danh mục.

Client tự tính khả năng mua, lượt còn lại và số lượng có thể mua, sau đó cập nhật cache cục bộ khi request thành công. Đây chỉ là cách UI phản ánh giao dịch, không phải bằng chứng về tính đúng đắn của giao dịch server.

### Các lỗi/rủi ro client đã quan sát

- Mẫu tham số request dùng chung có thể giữ lại trường từ lần gọi trước.
- Kiểm tra chi phí một đơn vị không đủ để xác nhận mua nhiều đơn vị.
- Thiếu dòng số dư tiền tệ không bị từ chối rõ ràng trong một nhánh kiểm tra.
- Cập nhật cache lạc quan có thể gặp vấn đề nếu response cũ hoặc request chồng lấn.
- View dialog có lỗi tham chiếu biến tiền tệ chưa định nghĩa.
- Bộ chọn số lượng không thực thi nhất quán giới hạn tối đa tại setter.
- Mystery store giả định payload có đủ các trường chuyên biệt.

Những lỗi này thuộc client cũ; chúng không chứng minh server cũng có lỗi tương tự.

### Kiến trúc nên áp dụng cho Hoa Linh

- API mua phải kiểm tra giá, số lượng, điều kiện, giới hạn, tồn kho và mọi loại tiền ở server.
- Trừ tiền, cấp thưởng, cập nhật bộ đếm và ghi ledger phải nằm trong một transaction nguyên tử.
- Dùng idempotency key để tránh giao dịch lặp khi retry.
- Trả purchase receipt có thẩm quyền để client cập nhật từ kết quả server, không tự suy diễn số dư/phần thưởng.
- Mỗi request nên tạo DTO mới, có schema rõ ràng; không tái sử dụng object tham số có thể thay đổi.
- Dùng registry danh mục có quan hệ entry point/tab tường minh, thay vì suy luận ID bằng phép tính.
- Kiểm thử các trường hợp request chồng lấn, thiếu resource, nhiều loại tiền, mua số lượng lớn, tranh chấp slot cuối và refresh đồng thời.

### Những gì vẫn chưa biết

Source client chưa đủ để kết luận ý nghĩa server của `maxTimes == 0`, các trường `pass`, `limit`, `hasNum`, chu kỳ refresh, cách tạo offer mystery, quy tắc reset, tính nguyên tử và xử lý retry. Các handler server vẫn là bằng chứng cần có trước khi chốt thiết kế nghiệp vụ.

---

- 2026-12-15: Bổ sung guide theo các kết quả truy vết consumer mới về feature unlock, vòng đời task, danh mục và view cửa hàng.
