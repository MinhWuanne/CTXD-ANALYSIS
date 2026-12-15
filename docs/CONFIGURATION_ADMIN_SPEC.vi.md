# Đặc tả quản lý cấu hình và Admin

Trạng thái: **Baseline phân tích / bản nháp v1**  
Bộ dữ liệu tham chiếu: client CTXD đã bản địa hóa, nhánh cấu hình CN.  
Mục đích: ghi lại các cấu trúc dữ liệu quan sát được và xác định một hệ thống quản lý cấu hình an toàn hơn, có server làm nguồn quyết định có thẩm quyền, dành cho Tam Quốc Truyền Kỳ – Hoa Linh.

> Nhãn bằng chứng: **ĐÃ XÁC NHẬN** = nhìn thấy trực tiếp trong source đã tải lên hoặc trong code tiêu thụ đã truy vết trước đó; **SUY LUẬN** = được cấu trúc/cách sử dụng gợi ý mạnh nhưng chưa chứng minh đầy đủ; **CHƯA RÕ** = cần truy vết thêm code tiêu thụ/server. CTXD là tài liệu tham chiếu để phân tích, không phải khuôn mẫu triển khai cần sao chép nguyên trạng.

---

## 1. Phạm vi

Tài liệu này bao quát bốn domain cấu hình ban đầu:

1. Danh mục tướng và các biến thể tướng.
2. Danh mục chức năng / metadata hiển thị tính năng.
3. Các gói bán trong cửa hàng và descriptor mua hàng.
4. Định nghĩa nhiệm vụ và metadata chuỗi nhiệm vụ.

Tài liệu cũng xác định các yêu cầu Admin ban đầu đối với việc biên soạn, kiểm định, quản lý phiên bản, phê duyệt, phát hành, rollback và audit.

Ngoài phạm vi của đợt này:

- Triển khai đầy đủ phía server cho việc trao thưởng và giao dịch mua hàng.
- Ý nghĩa chính xác của mọi enum dạng số trong CTXD.
- Engine đầy đủ để kiểm tra điều kiện hoàn thành nhiệm vụ.
- Giới hạn mua hàng và chu kỳ reset chính xác.
- Nội dung từ điển chuỗi bản địa hóa.
- Giá trị cân bằng gameplay production cho Hoa Linh.

## 2. Danh mục source và quy mô dữ liệu đo được

| Bảng nguồn | Số hàng đã phân tích | Các thông tin khóa / enum phân biệt |
|---|---:|---|
| `hero` | 1.090 | 254 `champ_id` khác nhau; toàn bộ 1.090 giá trị `id` đều duy nhất |
| `func` | 78 | 75 hàng có `show=1`, 3 hàng có `show=0`; 77 hàng có `pic` |
| `store` | 272 | 30 giá trị `type` khác nhau; 48 hàng có `limit` |
| `task` | 757 | Giá trị `type` gồm 3/4/7/14; 188 hàng có `next_task_id=0`; chưa quan sát thấy `id` trùng |

Tất cả trường trong các bảng Lua này đều được tuần tự hóa dưới dạng chuỗi có dấu nháy. Lớp import của Admin phải giữ nguyên văn bản nguồn và áp dụng phân tích cú pháp dựa trên schema; không được chuyển đổi hàng loạt mọi chuỗi trông giống số thành kiểu số.

## 3. Danh mục tướng

Nguồn: `config/source/data/CN/ConfigData_hero.lua`.

### 3.1. Các trường đã quan sát

| Trường | Vai trò quan sát được | Mức độ chắc chắn |
|---|---|---|
| `id` | Định danh duy nhất của hàng/biến thể; được dùng để tra cứu theo ID | ĐÃ XÁC NHẬN |
| `champ_id` | Định danh tướng chung được chia sẻ giữa nhiều hàng; client tạo index riêng | ĐÃ XÁC NHẬN |
| `pic` | Khóa tài nguyên hình ảnh, ví dụ `zhenji`, `zhanghe` | ĐÃ XÁC NHẬN |
| `name` | Khóa bản địa hóa, thường có dạng `fromserver_hero_...` | ĐÃ XÁC NHẬN |
| `intro` | Khóa bản địa hóa cho mô tả tướng | ĐÃ XÁC NHẬN |
| `extra_intro` | Khóa bản địa hóa bổ sung | ĐÃ XÁC NHẬN |
| `aptitude` | Nhóm phẩm chất/tư chất có giá trị dạng số | Trường đã xác nhận; ngữ nghĩa chính xác của thang giá trị CHƯA RÕ |
| `role` | Nhóm vai trò/lớp nhân vật có giá trị dạng số | Trường đã xác nhận; nhãn enum CHƯA RÕ |
| `star` | Giá trị tiến trình biến thể; mẫu tướng có các hàng từ sao 1–7 | ĐÃ XÁC NHẬN |
| `nation` | Nhóm quốc gia/thế lực có giá trị dạng số | Trường đã xác nhận; nhãn enum CHƯA RÕ |
| `sex` | Nhóm giới tính có giá trị dạng số | Trường đã xác nhận; ánh xạ enum CHƯA RÕ |
| `if_show` | Cờ hiển thị/hiện diện trong danh sách | SUY LUẬN, dựa trên tên trường và giá trị |
| `if_hero` | Cờ phân loại tướng so với thực thể khác | SUY LUẬN, dựa trên tên trường và giá trị |

### 3.2. Mô hình định danh

- `id` là khóa của từng hàng cấu hình duy nhất.
- `champ_id` gom nhiều hàng thuộc cùng một định danh tướng.
- Ví dụ: các hàng của Chân Cơ dùng chung `champ_id=1`, nhưng có `id` khác nhau tương ứng với giá trị sao từ 1 đến 7.
- Dữ liệu có 1.090 hàng nhưng chỉ có 254 `champ_id` khác nhau. Vì vậy Admin không được coi mỗi hàng là một tướng độc lập mà phải giữ quan hệ tướng cha/biến thể.
- `hero_evolution` là bảng ánh xạ liên quan, chứa `id`, `champ_id` và `new_id`; các ánh xạ quan sát được bao gồm ID cơ sở sang ID tiến hóa và các giai đoạn tiến hóa tiếp theo. Điều kiện đủ tư cách/chi phí tiến hóa chính xác không nằm trong bảng này và vẫn CHƯA RÕ.
- `hero_recruitment` liên kết `champ_id` với `version` và một hàng `id`; đây là quan hệ cấu hình/bể chiêu mộ, không phải định danh chính của tướng. Ý nghĩa các mã version cần được truy vết qua code tiêu thụ.

### 3.3. Quan sát về chất lượng dữ liệu

- Tất cả giá trị `id` đều duy nhất trong bộ dữ liệu CN đã kiểm tra.
- Có 254 giá trị `champ_id` khác nhau.
- Các giá trị sao quan sát được: từ 1 đến 7.
- Giá trị `if_show`: 731 hàng bằng 1 và 359 hàng bằng 0.
- Giá trị `if_hero`: 1.078 hàng bằng 1 và 12 hàng bằng 0.
- Có bản ghi thiếu `name` hoặc các trường bản địa hóa mô tả; quy trình import phải cho phép trường mô tả tùy chọn nhưng vẫn yêu cầu các trường định danh và phân loại gameplay theo schema cuối cùng.

### 3.4. Yêu cầu Admin — Tướng

Admin nên cung cấp:

- Danh sách định danh tướng, nhóm theo `champ_id`.
- Trình chỉnh sửa biến thể, nhóm theo `id` và `star`.
- Xem trước khả năng phân giải tài nguyên `pic` và tên/mô tả đã bản địa hóa.
- Bộ lọc theo quốc gia/thế lực, vai trò, tư chất, sao, trạng thái hiển thị và phân loại tướng.
- Các panel liên quan cho ánh xạ tiến hóa và thành viên bể chiêu mộ.
- Kiểm định ID `id` trùng, nhóm biến thể mồ côi, đích tiến hóa không hợp lệ, thiếu khóa tài nguyên, giá trị enum không hợp lệ và thiếu khóa bản địa hóa bắt buộc.

Không suy đoán ý nghĩa của các mã số role/nation/aptitude chỉ dựa vào con số. Hãy duy trì từ điển enum kèm nguồn gốc bằng chứng và chỉ bật nhãn dễ hiểu cho người dùng sau khi code tiêu thụ phía client/server xác nhận.

## 4. Danh mục chức năng và khả năng hiển thị tính năng

Nguồn: `config/source/data/CN/ConfigData_func.lua`.

### 4.1. Các trường đã quan sát

| Trường | Vai trò quan sát được | Mức độ chắc chắn |
|---|---|---|
| `func_id` | ID chức năng; dự kiến là khóa tra cứu | ĐÃ XÁC NHẬN |
| `func_name` | Khóa bản địa hóa tên chức năng | ĐÃ XÁC NHẬN |
| `func_desc` | Khóa bản địa hóa mô tả | ĐÃ XÁC NHẬN |
| `conditions` | Giá trị dạng khóa bản địa hóa trong bộ dữ liệu này; chưa chứng minh là logic mở khóa có thể thực thi | Đã xác nhận giá trị được lưu; ngữ nghĩa CHƯA RÕ |
| `pic` | Khóa icon/tài nguyên tùy chọn | ĐÃ XÁC NHẬN |
| `show` | Cờ hiển thị, giá trị 0/1 | ĐÃ XÁC NHẬN |

### 4.2. Quan sát và giới hạn

- Có 78 bản ghi; 75 bản ghi có `show=1`, 3 bản ghi có `show=0`.
- 77 bản ghi có `pic`; một hàng không có trường này.
- `func_name`, `func_desc` và `conditions` chứa các khóa như `fromserver_func_10001`, `fromserver_func_20001` và `fromserver_func_30001`.
- Đây là bằng chứng về cơ chế tham chiếu gián tiếp qua khóa bản địa hóa. Điều đó **không** chứng minh `conditions` chứa điều kiện mở khóa thực tế.
- Tìm kiếm code tiêu thụ trước đó phát hiện `func` được đọc trong `FunctionNewMgr.lua`, `UnLockMgr.lua` và `UIPowerAccess.lua`. Phần triển khai đầy đủ của các nơi tiêu thụ này chưa được tải lên repository, vì vậy hành vi chính xác về hiển thị, mở khóa và điều hướng vẫn CHƯA RÕ.

### 4.3. Yêu cầu Admin — Chức năng

Admin nên tách biệt ba khái niệm mà source có vẻ đang gộp chung hoặc chưa thể hiện rõ:

1. **Metadata danh mục:** mã chức năng ổn định, tên hiển thị, mô tả, icon.
2. **Trạng thái trình bày:** chức năng có xuất hiện trong menu, lối tắt hoặc hướng dẫn hay không.
3. **Chính sách mở khóa:** biểu thức điều kiện được server đánh giá, có loại điều kiện và tham số tường minh.

Các tính năng bắt buộc:

- Danh mục chức năng có mã ổn định, bất biến.
- Xem trước icon và phân giải khóa bản địa hóa.
- Công tắc riêng cho trạng thái hoạt động của danh mục và khả năng hiển thị với người chơi.
- Trình tạo chính sách mở khóa với điều kiện có kiểu dữ liệu (ví dụ: cấp người chơi, hoàn thành nhiệm vụ, điều kiện tiên quyết của tính năng), không dùng Lua thực thi tùy ý.
- Xem trước/mô phỏng bằng hồ sơ người chơi thử nghiệm.
- Kiểm định ID chức năng trùng, thiếu tham chiếu icon/bản địa hóa, điều kiện tiên quyết tạo vòng lặp và tham chiếu đến chức năng/nhiệm vụ không tồn tại.

Không coi khóa bản địa hóa trong source `conditions` là quy tắc mở khóa thực tế cho đến khi code tiêu thụ liên quan hoặc code server xác nhận.

## 5. Các gói bán trong cửa hàng

Nguồn: `config/source/data/CN/ConfigData_store.lua`.

### 5.1. Các trường đã quan sát

| Trường | Vai trò quan sát được | Mức độ chắc chắn |
|---|---|---|
| `id` | Định danh duy nhất của gói/hàng cấu hình | ĐÃ XÁC NHẬN |
| `type` | Mã nhóm cửa hàng/danh mục; giá trị từ 1–30 | Đã xác nhận là trường nhóm; nhãn CHƯA RÕ |
| `items` | Descriptor phần thưởng/sản phẩm | ĐÃ XÁC NHẬN |
| `times` | Tham số số lượng/số lần mua có dạng số | Đã xác nhận là trường; ý nghĩa chính xác CHƯA RÕ |
| `cost` | Descriptor giá | ĐÃ XÁC NHẬN |
| `limit` | Descriptor giới hạn mua/điều kiện đủ tư cách, không bắt buộc | Đã xác nhận là trường; cơ chế áp dụng/đặt lại CHƯA RÕ |

### 5.2. Cú pháp descriptor đã quan sát

Ví dụ trong bộ dữ liệu:

- Descriptor vật phẩm/phần thưởng: `item,1021,5`, `gold,100000`, `soul,300`, `token,2,1`, `randomWeight,3001`, `dynamic,1`.
- Descriptor chi phí: `diamond,10`, `repute,1500`, `contribute,1500`, `item,5500,1` và các định danh tiền tệ khác.
- Descriptor giới hạn: `official,20`, `forceLv,1`, `playerLevel,48`, `storeLv,1`, `kindom,1;canBuyToken,3`.

Đây là các giao thức chuỗi rút gọn, không phải nhãn văn bản thông thường. Descriptor phân tách bằng dấu phẩy có thể chứa loại tài nguyên và một hoặc nhiều tham số; chuỗi giới hạn phân tách bằng dấu chấm phẩy có thể mã hóa nhiều điều kiện. Cần truy vết số lượng/thứ tự tham số và ngữ nghĩa chính xác trước khi import vào schema production.

### 5.3. Yêu cầu Admin — Cửa hàng

Admin nên cung cấp:

- Danh sách gói bán có bộ lọc theo danh mục/loại cửa hàng, vật phẩm, tiền tệ và trạng thái.
- Trình tạo sản phẩm/phần thưởng có cấu trúc (loại tài nguyên + ID tài nguyên + số lượng).
- Trình tạo giá có cấu trúc (tiền tệ/tài nguyên + số lượng).
- Trình tạo giới hạn mua hỗ trợ nhiều điều kiện có kiểu dữ liệu.
- Trường số lần/số lượng mua tường minh, có ngữ nghĩa được tài liệu hóa.
- Lịch bắt đầu/kết thúc, phạm vi khu vực/server, điều kiện người chơi và trạng thái phát hành cho Hoa Linh.
- Xem trước gói bán như cách người chơi nhìn thấy.
- Kiểm định an toàn giao dịch: giá không âm; số lượng phần thưởng dương; vật phẩm/tiền tệ được tham chiếu phải tồn tại; chính sách giới hạn phải nhất quán nội bộ.

Đối với Hoa Linh, không lưu các chuỗi phân tách tùy ý làm mô hình dữ liệu chuẩn trong database. Hãy lưu các bản ghi có kiểu dữ liệu đã chuẩn hóa và chỉ tạo payload tương thích client tại ranh giới adapter nếu cần.

**Quy tắc bảo mật quan trọng:** client có thể hiển thị giá và thông tin gói bán, nhưng server phải tự xác minh giá, điều kiện đủ tư cách, giới hạn mua, khấu trừ tiền tệ và trao thưởng trong một giao dịch nguyên tử. Giá hoặc giá trị phần thưởng do client gửi lên không bao giờ có thẩm quyền quyết định.

## 6. Định nghĩa nhiệm vụ

Nguồn: `config/source/data/CN/ConfigData_task.lua`.

### 6.1. Các trường đã quan sát

| Trường | Vai trò quan sát được | Mức độ chắc chắn |
|---|---|---|
| `id` | Định danh duy nhất của định nghĩa nhiệm vụ | ĐÃ XÁC NHẬN |
| `type` | Mã loại/danh mục nhiệm vụ | Đã xác nhận là trường enum; nhãn CHƯA RÕ |
| `sub_type` | Phân loại phụ của nhiệm vụ | Đã xác nhận là trường enum; nhãn CHƯA RÕ |
| `intro` | Khóa bản địa hóa nội dung nhiệm vụ | ĐÃ XÁC NHẬN |
| `access` | Descriptor điều hướng/hành động; ví dụ gọi tên manager/scene phía client | SUY LUẬN |
| `next_task_id` | Liên kết đến nhiệm vụ tiếp theo; giá trị 0 được dùng làm dấu kết thúc/không có nhiệm vụ kế trong các hàng đã quan sát | Đã xác nhận là trường liên kết; ngữ nghĩa chuỗi đầy đủ CHƯA RÕ |
| `name` | Khóa bản địa hóa tùy chọn, chỉ xuất hiện ở một phần nhỏ bản ghi | ĐÃ XÁC NHẬN |

### 6.2. Phân bố dữ liệu đã quan sát

- 757 hàng.
- `type=3`: 134 hàng.
- `type=4`: 447 hàng.
- `type=7`: 172 hàng.
- `type=14`: 4 hàng.
- `next_task_id=0`: 188 hàng.
- Chưa quan sát thấy giá trị `id` trùng.
- 675 hàng có descriptor `access`.
- Các tiền tố `access` ví dụ gồm `WorldScene`, `EmperorCityScene`, `ChapterMgr`, `SacrificeMgr`, `HeroMgr`, `EquipmentMgr`, `ChargeMgr` và `StoreMgr`.

Các giá trị trong `access` có vẻ mô tả nơi/cách client điều hướng đến tính năng liên quan. Không được thực thi chúng như tên phương thức tùy ý trên server. Ý nghĩa enum của `type` và `sub_type` vẫn CHƯA RÕ.

### 6.3. Quan hệ giữa các nhiệm vụ

- `next_task_id` biểu thị quan hệ nhiệm vụ có hướng và có thể dùng để dựng chuỗi nhiệm vụ.
- Admin phải phát hiện ID đích bị thiếu, liên kết đến chính nó, chu trình và chuyển tiếp không hợp lệ giữa các chuỗi.
- Một chuỗi nhiệm vụ không nhất thiết là một trình tự tuyến tính đơn giản; cần kiểm tra điều này qua task manager và logic phản hồi từ server.
- Trường `access` là metadata trình bày/điều hướng và cần tách khỏi điều kiện hoàn thành nhiệm vụ.
- Các điều kiện hoàn thành và phần thưởng không được thể hiện đầy đủ trong các trường quan sát ở bảng này; có thể cần payload server hoặc các bảng khác. Không tự suy diễn chúng từ `intro` hay `access`.

### 6.4. Yêu cầu Admin — Nhiệm vụ

Admin nên cung cấp:

- Danh mục nhiệm vụ có bộ lọc theo type, subtype, ID và trạng thái phát hành.
- Trực quan hóa chuỗi/đồ thị bằng `next_task_id`.
- Xem trước văn bản đã bản địa hóa.
- Bộ chọn đích điều hướng có kiểu dữ liệu thay vì chuỗi `access` thô.
- Tách riêng trạng thái kích hoạt nhiệm vụ, khoảng thời gian khả dụng và chính sách đủ điều kiện của người chơi.
- Trình chỉnh sửa điều kiện hoàn thành và phần thưởng dựa trên schema tường minh (sẽ đặc tả sau khi truy vết payload server).
- Kiểm định ID trùng, thiếu đích nhiệm vụ tiếp theo, chu trình, nhiệm vụ mồ côi, enum không hợp lệ, đích điều hướng hỏng, thiếu khóa bản địa hóa và chuỗi không thể tiếp cận.
- Mô phỏng chạy thử với người chơi mẫu, bao gồm tiến trình từ nhiệm vụ này sang nhiệm vụ tiếp theo.

## 7. Quan hệ giữa các domain

| Quan hệ | Bằng chứng | Cách Admin xử lý |
|---|---|---|
| Định danh tướng → biến thể tướng | `champ_id` nhóm nhiều hàng `hero.id` | Chỉnh sửa quan hệ cha/con |
| Tướng → ánh xạ tiến hóa | `hero_evolution.champ_id/new_id` | Kiểm tra toàn vẹn tham chiếu và đồ thị |
| Tướng → bể chiêu mộ | `hero_recruitment.champ_id/version` | Trình chỉnh sửa thành viên bể |
| Chức năng → chính sách mở khóa | Khóa bản địa hóa `func.conditions`; vẫn cần code tiêu thụ | Giữ metadata và chính sách riêng biệt |
| Gói cửa hàng → vật phẩm/tiền tệ | Descriptor `items` và `cost` | Kiểm tra khóa ngoại đến danh mục vật phẩm/tiền tệ |
| Gói cửa hàng → chính sách giới hạn | Descriptor `limit` tùy chọn | Trình chỉnh sửa nhiều quy tắc có kiểu dữ liệu |
| Nhiệm vụ → nhiệm vụ tiếp theo | `next_task_id` | Kiểm định đồ thị và chuỗi |
| Nhiệm vụ → đích điều hướng | Descriptor `access` | Registry route có kiểu dữ liệu |

## 8. Mô hình dữ liệu cấu hình Hoa Linh đề xuất

Mô hình chuẩn (mang tính khái niệm; schema vật lý cuối cùng sẽ theo thiết kế database):

- `config_pack`: id, code, version, region, environment, game_build_min, game_build_max, status, checksum, created_by, approved_by, published_at.
- `config_release`: tham chiếu snapshot bất biến, phiên bản pack, phiên bản schema, ghi chú phát hành, checksum.
- `hero_definition`: mã tướng ổn định, khóa bản địa hóa, khóa tài nguyên, nation, role, sex, aptitude, các cờ hiển thị/phân loại.
- `hero_variant`: ID định nghĩa tướng, mã biến thể, star/tier, thuộc tính tiến trình, trạng thái.
- `hero_evolution_rule`: tướng/biến thể nguồn, tướng/biến thể đích, yêu cầu, chi phí, thứ tự.
- `recruitment_pool_entry`: ID bể, tham chiếu tướng, trọng số/tỷ lệ, khoảng thời gian khả dụng, khu vực.
- `function_definition`: mã chức năng ổn định, khóa tên/mô tả, khóa icon, metadata hiển thị.
- `feature_unlock_rule`: tham chiếu chức năng, nhóm điều kiện có kiểu dữ liệu, độ ưu tiên, khoảng thời gian hiệu lực.
- `store_offer`: mã gói bán ổn định, danh mục, khóa tiêu đề, khả năng khả dụng, lịch, trạng thái.
- `store_offer_reward`: tham chiếu gói bán, loại/tham chiếu tài nguyên, số lượng.
- `store_offer_price`: tham chiếu gói bán, loại/tham chiếu tiền tệ, số lượng.
- `store_purchase_limit`: tham chiếu gói bán, quy tắc giới hạn có kiểu dữ liệu, giá trị giới hạn, chính sách reset.
- `task_definition`: mã nhiệm vụ ổn định, type/subtype, khóa văn bản, đích điều hướng, trạng thái.
- `task_transition`: nhiệm vụ nguồn, nhiệm vụ đích, điều kiện/thứ tự chuyển tiếp.
- `task_condition`: tham chiếu nhiệm vụ, điều kiện hoàn thành có kiểu dữ liệu, tham số.
- `task_reward`: tham chiếu nhiệm vụ, loại/tham chiếu tài nguyên, số lượng.
- `localization_entry`: locale, key, text, trạng thái rà soát.
- `asset_reference`: khóa tài nguyên, đường dẫn asset, loại asset, checksum, trạng thái khả dụng.
- `config_audit_log`: actor, hành động, entity, snapshot trước/sau, timestamp, lý do.
- `config_approval`: release, người tạo, người đánh giá, quyết định, timestamp, nhận xét.

Mọi thực thể cấu hình phải có khóa chính nội bộ bất biến và mã nghiệp vụ ổn định. Các bản phát hành đã publish là bất biến; chỉnh sửa phải tạo phiên bản draft mới.

## 9. Quy trình Admin và phân quyền

### 9.1. Quy trình

1. Tạo config pack ở trạng thái draft.
2. Import hoặc tạo bản ghi.
3. Kiểm định schema và các tham chiếu chéo.
4. Xem trước màn hình/tình huống tiến trình ảnh hưởng đến người chơi.
5. Chạy mô phỏng/bộ dữ liệu kiểm thử.
6. Gửi để review.
7. Người review phê duyệt hoặc từ chối kèm nhận xét.
8. Publish một release bất biến.
9. Theo dõi lỗi/chỉ số.
10. Rollback bằng cách kích hoạt release trước đó; không bao giờ sửa trực tiếp snapshot đã publish.

### 9.2. Mô hình vai trò

- **Viewer (Người xem):** đọc cấu hình và lịch sử release.
- **Editor (Người chỉnh sửa):** tạo/sửa draft và chạy kiểm định.
- **Reviewer (Người đánh giá):** phê duyệt/từ chối draft; không được phê duyệt thay đổi do chính mình tạo.
- **Publisher (Người phát hành):** kích hoạt release đã duyệt và rollback.
- **Super Admin (Quản trị viên cấp cao):** quản lý quyền và các biện pháp kiểm soát khẩn cấp.

Các thiết lập kinh tế nhạy cảm, giá cửa hàng, gói bán trả phí, phần thưởng và hệ số tiến trình cần chính sách phê duyệt và audit chặt chẽ hơn.

## 10. Kiểm định và điều kiện phát hành

Một release không được phép publish nếu chưa đáp ứng:

- Tất cả trường bắt buộc và kiểu dữ liệu hợp lệ.
- Khóa chính và mã ổn định không trùng.
- Tất cả tham chiếu ngoại đều được phân giải.
- Giá trị enum tồn tại trong registry enum có version.
- Khóa bản địa hóa và tham chiếu asset được phân giải cho locale/build bắt buộc.
- Đồ thị nhiệm vụ và đồ thị tiến hóa tướng vượt qua kiểm tra chu trình/đích.
- Định nghĩa phần thưởng và chi phí cửa hàng hợp lệ, có thể được server thực thi.
- Không chứa biểu thức thực thi không được hỗ trợ hoặc đoạn Lua thô.
- Kiểm tra migration/tương thích schema thành công.
- Checksum release và snapshot bất biến được tạo.

Có thể cho phép cảnh báo đối với trường nghệ thuật/văn bản tùy chọn, nhưng tham chiếu quan trọng đối với gameplay bị thiếu phải là lỗi chặn phát hành.

## 11. Kiến trúc runtime và bảo mật

- Admin chỉ ghi draft; không trực tiếp thay đổi trạng thái game đang chạy.
- API kiểm tra quyền và các thao tác trên draft.
- Config service kiểm định, quản lý phiên bản, tạo snapshot và publish các pack.
- Game server tải snapshot cấu hình bất biến, có version.
- Client chỉ nhận các trường cần cho trình bày và tương tác.
- Server giữ quyền quyết định có thẩm quyền đối với mở khóa, hoàn thành nhiệm vụ, kiểm tra mua hàng, thay đổi tiền tệ, trao thưởng, tiến trình tướng và mọi kết quả cạnh tranh.
- Publish phải nguyên tử: tất cả instance game server cùng chuyển sang một version release hoặc cùng giữ version trước đó.
- Mỗi giao dịch người chơi phải ghi lại version cấu hình đã dùng để đưa ra quyết định.
- Endpoint môi trường, thông tin xác thực, khóa ký và secrets phải nằm ngoài dữ liệu cấu hình game.

## 12. Các nội dung cần điều tra trước khi triển khai

1. Tải lên và kiểm tra code tiêu thụ của `func`, `store` và `task` để làm rõ ý nghĩa enum và hành vi runtime.
2. Truy vết `FunctionNewMgr.lua`, `UnLockMgr.lua` và `UIPowerAccess.lua` để xác định ngữ nghĩa hiển thị/mở khóa tính năng.
3. Xác định handler request mua hàng và các trường phản hồi server; làm rõ ý nghĩa thực tế của `times`, từng `type` và mỗi descriptor giới hạn.
4. Truy vết giao thức task manager/server để xác định ý nghĩa type/subtype, điều kiện hoàn thành, phần thưởng và phân nhánh chuỗi.
5. Kiểm tra từ điển bản địa hóa cho `fromserver_hero_*`, `fromserver_func_*` và `fromserver_task_*`.
6. Truy vết định nghĩa vật phẩm/tiền tệ để kiểm tra tham chiếu cửa hàng.
7. Xác nhận bảng CN và các khu vực khác có dùng chung schema hay không, đồng thời xác định ID dữ liệu có ổn định giữa các khu vực hay không.

## 13. Quyết định triển khai hiện tại

Ưu tiên triển khai **nền tảng cấu hình phía server và Admin trước**. Xây dựng hạ tầng tổng quát cho config-pack, draft, kiểm định, phê duyệt, audit, publish và rollback trước khi phát triển các màn hình chuyên biệt cho tướng/cửa hàng/nhiệm vụ.

Không hard-code các giả định enum của CTXD vào engine mới. Cần làm rõ từng enum thông qua truy vết code tiêu thụ và các quyết định thiết kế tường minh của Hoa Linh.

---

- 2026-12-15: Bản dịch tiếng Việt được tạo từ `CONFIGURATION_ADMIN_SPEC.md` trên nhánh `main`. Giữ nguyên các tên trường, enum, đường dẫn source và tên bảng kỹ thuật.


## 14. Hành vi đã truy vết từ code tiêu thụ: mở khóa tính năng, cửa hàng và nhiệm vụ (ĐÃ XÁC NHẬN / MỘT PHẦN)

Phần này ghi nhận hành vi được xác minh từ các module client đã tải lên. Cần phân biệt cấu hình tĩnh với trạng thái riêng của từng người chơi do server trả về.

### 14.1. Danh mục chức năng và trạng thái mở khóa

**Nguồn:** `ConfigData_func.lua`, `FunctionNewMgr.lua`, `UnLockMgr.lua` và `UIPowerAccess.lua`.

- Danh mục chức năng có 78 hàng, gồm các trường `func_id`, `func_name`, `func_desc`, `conditions`, `pic` và `show`.
- `UnLockMgr.Init()` nạp danh mục qua `Config.GetData("func")`.
- Danh sách chức năng đã mở khóa thực tế được khởi tạo riêng bằng `UnLockMgr.InitList(list)`; đầu vào là trạng thái người chơi do server cung cấp. Push từ server có `data.num` sẽ thêm `funcId` tương ứng vào danh sách cục bộ và xóa các dấu khóa phù hợp.
- `GetUnLockState(funcid)` kiểm tra chức năng có nằm trong danh sách do server cung cấp hay không; giá trị `-1` được xem là luôn mở khóa.
- `conditions` được dùng làm nội dung giải thích hiển thị khi người chơi chọn một điều khiển đang khóa. Consumer đã kiểm tra không phân tích trường này như biểu thức điều kiện.
- `FunctionNewMgr` nhận từng bản ghi chức năng vừa mở khóa. Nó đối chiếu `itemId` trong push với `func.func_id`; nếu hàng danh mục khớp có `show == 0`, hàng đó được đưa vào hàng đợi thông báo mở khóa. Đây là hành vi trình bày, không phải quyết định mở khóa có thẩm quyền.
- `UIPowerAccess` gọi `player@getStrongerWays`. Phản hồi cung cấp các trường theo từng mục như `accessTips`, `formPointName`, `opened`, `limitFunc`, `type`, `itemId` và `pic`. Client dùng `limitFunc` để tra chuỗi giải thích `conditions`, đồng thời dùng `opened` để chọn trạng thái UI.

**Yêu cầu cho Hoa Linh:**
- Tách định nghĩa chức năng khỏi bản ghi cấp quyền mở khóa theo từng người chơi.
- Lưu điều kiện mở khóa dưới dạng quy tắc có kiểu và version; game server là nơi đánh giá. Không dùng nội dung `conditions` đã bản địa hóa làm logic thực thi.
- Ghi nhận sự kiện mở khóa theo cách idempotent, lưu nguồn cấp quyền, thời điểm, tác nhân/hệ thống và version cấu hình.
- Tách chính sách thông báo (có hiển thị thông báo hay không và hiển thị thế nào) khỏi trạng thái mở khóa.
- Kiểm tra mọi tham chiếu chức năng trong dữ liệu điều hướng đều trỏ đến một định nghĩa chức năng hợp lệ.

### 14.2. Danh mục cửa hàng và luồng mua hàng

**Nguồn:** `ConfigData_store.lua` và `StoreMgr.lua`.

Bảng cửa hàng CN có 272 hàng. Các trường quan sát được:

| Trường | Biểu diễn quan sát được | Diễn giải hiện tại |
|---|---|---|
| `id` | Chuỗi có dạng số | ID bản ghi/gói bán tĩnh |
| `type` | Chuỗi có dạng số | Bộ chọn loại/danh mục cửa hàng; có 30 giá trị phân biệt |
| `items` | Chuỗi phân tách bằng dấu phẩy | Descriptor phần thưởng; có tiền tố `randomWeight`, `gold`, `item`, `soul` |
| `times` | Chuỗi có dạng số | Tham số số lượng/lượt; ý nghĩa chính xác phía server còn bỏ ngỏ |
| `cost` | Chuỗi phân tách bằng dấu phẩy | Descriptor tiền tệ/tài nguyên; có 22 tiền tố phân biệt |
| `limit` | Chuỗi tùy chọn, phân tách bằng dấu phẩy | Descriptor giới hạn mua; có tiền tố như `official`, `forceLv`, `nga`, `contend`, `kindom`, `playerLevel`, `storeLv` |

Consumer xác nhận luồng request sau:

1. `StoreMgr.SetEnterTypes(type)` ủy quyền chọn danh mục cho `StoreConstant.GetTypes(type)`.
2. Khi chọn danh mục, client gửi yêu cầu danh sách biểu diễn bằng `{name = "getList", type = curStoreType}` thông qua `StoreData:LoadListDatas()`.
3. UI được điền từ dữ liệu vật phẩm, tiền tệ và làm mới do server trả về.
4. Trước khi mua, client kiểm tra số lượt mua còn lại và gọi `CheckValidByIndex(index)`. Một số danh mục cho phép chọn số lượng mua.
5. Request mua được biểu diễn bằng `{name = "buy", storeId = ..., num = ...}` và gửi qua `StoreData:LoadBuyData()`.
6. Client chỉ cập nhật phần trình bày vật phẩm/tiền tệ sau khi data manager báo thành công.
7. Thao tác làm mới dùng luồng refresh của data manager và hiển thị xác nhận giới hạn/chi phí nếu cần.

**Ranh giới quan trọng:** tại thời điểm phân tích ban đầu, `StoreData.lua`, `StoreConstant.lua` và phần triển khai server chưa có trong tập consumer được tải lên. Vì vậy, envelope truyền tải chính xác, schema phản hồi server, ánh xạ loại cửa hàng, chu kỳ reset, ngữ nghĩa giới hạn và ý nghĩa của `times` chưa được xác nhận. Kiểm tra phía client chỉ là biện pháp UX; server phải kiểm tra lại tồn kho, điều kiện, giới hạn, tiền tệ, giá và việc trao thưởng trong một giao dịch nguyên tử.

**Yêu cầu cho Hoa Linh:**
- Chuẩn hóa offer, nhóm phần thưởng, chi phí tiền tệ, điều kiện đủ tư cách, giới hạn mua, chính sách reset và vị trí cửa hàng thành các thực thể có kiểu.
- Dùng các dòng phần thưởng/chi phí có cấu trúc thay cho chuỗi phân tách bằng dấu phẩy.
- Khai báo rõ offer mua một lần, mua theo số lượng, có thể làm mới, giới hạn thời gian hay giới hạn tồn kho.
- Xử lý mua hàng theo giao dịch và idempotent; lưu version giá/cấu hình thực tế đã tính phí.
- Chỉ xem khả năng chi trả và số lượt còn lại do client tính là thông tin tham khảo.

### 14.3. Danh mục nhiệm vụ và vòng đời nhiệm vụ của người chơi

**Nguồn:** `ConfigData_task.lua`, `MissionMgr.lua`, `MissionViewMgr.lua` và `WRwjxMgr.lua`.

Bảng task CN có 757 hàng với các trường quan sát được `id`, `type`, `sub_type`, `intro`, `access`, `next_task_id` và `name` tùy chọn. Phân bố `type`: 3 có 134 hàng, 4 có 447 hàng, 7 có 172 hàng và 14 có 4 hàng. Giá trị `sub_type` quan sát được là 0 và 1. Mọi hàng đều có trường `next_task_id`; dữ liệu CN đã kiểm tra dùng 0 làm dấu kết thúc, mọi đích khác 0 đều tồn tại trong bảng 757 hàng. Bốn bản ghi type 14 tạo thành chuỗi `15001 -> 15002 -> 15003 -> 15004 -> 0`. Không được nhầm enum `type` cấu hình thô này với các loại danh sách nhiệm vụ của người chơi bên dưới.

Client nhiệm vụ định nghĩa một enum loại danh sách riêng:
- 3 = nhiệm vụ chính;
- 4 = thành tựu;
- 5 = nhiệm vụ hằng ngày;
- 10 = nhiệm vụ nhánh.

Trạng thái nhiệm vụ người chơi:
- 1 = chưa nhận;
- 2 = đang thực hiện;
- 3 = hoàn thành và đã nhận thưởng;
- 4 = thất bại.

Luồng giao thức/trạng thái quan sát được:

- Yêu cầu danh sách: `task@getList` với `{type = taskType}`; phản hồi thành công có `data.tasks`. Dữ liệu nhiệm vụ hằng ngày còn có `dailyLive`.
- Push tiến độ: `push@taskRequestChange` mang loại nhiệm vụ, task VID, request ID, giá trị hiện tại, giá trị yêu cầu, tên request và trạng thái hoàn thành. Client cập nhật request tương ứng trong task cache.
- Push trạng thái nhiệm vụ: `push@taskChange` thay thế/cập nhật bản ghi task theo loại nhiệm vụ và task VID.
- Yêu cầu nhận thưởng: `task@getRewards` với `{type = taskType, vid = vid}`; phản hồi thành công có `rewardList`.
- Tiến độ hoạt động hằng ngày dùng `push@dailyLiveness`; nhận thưởng rương hoạt động dùng `task@getDailyTaskBoxReward` với ID cấp hoạt động được cấu hình.
- Dữ liệu UI task được cache theo loại nhiệm vụ và task VID; client dựa vào trạng thái và cờ hoàn thành từ server để quyết định cách hiển thị thao tác/chấm đỏ.

Riêng `WRwjxMgr` nạp `Config.GetData("task")` và lập chỉ mục các hàng có config `type == "14"` theo ID. Nó nhận đối tượng tiến độ nhiệm vụ hướng dẫn gồm `taskId`, `taskVid` và `requestList`. Việc hiển thị phụ thuộc cấp người chơi: hiện trong khoảng cấp lớn hơn 11 và nhỏ hơn 20; bị xóa khi cấp từ 20 trở lên. Điều này xác nhận config task type 14 được tiêu thụ bởi luồng hướng dẫn thế giới riêng, không phải ánh xạ một-một đơn giản với bốn loại danh sách nhiệm vụ.

**Yêu cầu cho Hoa Linh:**
- Tách định nghĩa nhiệm vụ bất biến khỏi instance nhiệm vụ và sự kiện tiến độ của từng người chơi.
- Mô hình hóa mục tiêu bằng predicate có kiểu, đích, tiến độ hiện tại, chính sách hoàn thành và phạm vi reset rõ ràng.
- Mô hình hóa chuyển tiếp nhiệm vụ thành đồ thị có hướng; kiểm tra đích thiếu, chu trình ngoài dự kiến, định nghĩa không thể tiếp cận và nhánh mơ hồ.
- Việc nhận, hoàn thành, nhận thưởng, thất bại và hết hạn phải là chuyển trạng thái do server quyết định.
- Nhận thưởng phải idempotent và nguyên tử; không suy ra quyền nhận thưởng chỉ từ cờ hoàn thành phía client.
- Tách nhiệm vụ thường, nhiệm vụ hướng dẫn/thế giới, nhiệm vụ quốc gia và hoạt động liên server thành domain riêng, nhưng có thể dùng chung primitive mục tiêu/phần thưởng.

### 14.4. Domain nhiệm vụ quốc gia và liên server

**Nguồn:** `WNTaskMgr.lua`, `NationTaskUIMgr.lua`, `NationTaskMgr.lua`, `KfgzTaskMgr.lua`, `KfyzTaskMgr.lua` và `AllStarGameTaskMgr.lua`.

- World task manager tiêu thụ snapshot và push event của nhiệm vụ quốc gia, gồm ID nhiệm vụ, lượt/trạng thái task, tiến độ request và tiến độ chiếu thư.
- Dữ liệu chiếu thư gồm danh sách request, serial/giới hạn serial, trạng thái hoàn thành và một giá trị trạng thái riêng dùng cho logic chấm đỏ.
- Việc lấy dữ liệu chiếu thư được định tuyến đến các namespace request khác nhau cho quốc gia thông thường, liên quốc gia, viễn chinh liên server và các chế độ khác; ví dụ `nation@getEdictTask`, `cross@nation@getEdictTask`, `yz@nation@getEdictTask`.
- Các manager UI nhiệm vụ quốc gia đăng ký những namespace push riêng cho chế độ thường, liên quốc gia, viễn chinh và các chế độ khu vực khác.
- Nhận thưởng viễn chinh liên server được biểu diễn bằng `yz@getNationTaskReward` với `{target = id}`.
- Các file manager đã kiểm tra chủ yếu điều phối view và trạng thái theo push; chúng không xác lập quy tắc có thẩm quyền về tính điểm, lịch, ghép trận, điều kiện tham gia hoặc tính thưởng.

**Ranh giới thiết kế:** Những hoạt động này nên là module domain riêng với lịch, phạm vi, người tham gia, vòng, tính điểm và sổ cái phần thưởng do server quản lý. Không gộp chúng vào bảng `task_definition` thông thường chỉ vì UI đều gọi chúng là nhiệm vụ.

### 14.5. Bằng chứng còn cần thu thập

1. Kiểm tra các view cửa hàng và handler server liên quan để xác nhận trường chỉ phục vụ trình bày, schema phản hồi, chính sách refresh/reset và ngữ nghĩa mua hàng có thẩm quyền; `StoreData.lua` và `StoreConstant.lua` hiện đã được tải lên và truy vết.
2. Truy vết handler phía server (nếu có) cho `getList`, `buy`, `task@getList`, `task@getRewards` và endpoint nhiệm vụ quốc gia.
3. Kiểm tra bốn hàng task type 14 và consumer UI/model tương ứng để xác định ngữ nghĩa hướng dẫn chính xác.
4. Kiểm tra consumer localization và điều hướng cho `conditions`, `intro`, `access` và `next_task_id`.
5. Xác minh tính toàn vẹn đồ thị task và xác định `next_task_id` chỉ hỗ trợ tiến trình tuyến tính hay có phân nhánh do server chọn.
6. Kiểm tra định nghĩa cấp hoạt động hằng ngày và chuyển trạng thái nhận thưởng.

### 14.6. Truy vết module cửa hàng: định tuyến danh mục, giao thức, cập nhật cache và kiểm tra hợp lệ

**Nguồn:** `StoreMgr.lua`, `StoreData.lua`, `StoreConstant.lua` và `ConfigData_store.lua`.

#### Registry danh mục và định tuyến

Client khai báo ID danh mục cửa hàng trong `StoreConstant.lua`:

| ID | Hằng số | Vai trò quan sát được |
|---:|---|---|
| 0 | `none` | Không có cửa hàng đang hoạt động |
| 1 | `blackStore` | Chợ đen |
| 2 | `imperialDisposableStore` | Cửa hàng một lần của hoàng cung |
| 3 | `imperialStore` | Cửa hàng hoàng cung |
| 4 | `nationDisposableStore` | Cửa hàng một lần quốc gia |
| 5 | `nationStore` | Cửa hàng quốc gia |
| 6 | `awakeningStore` | Cửa hàng thức tỉnh |
| 7 | `chamberDisposableStore` | Cửa hàng một lần của chamber |
| 8 | `chamberStore` | Cửa hàng chamber |
| 9 | `landMineWarDisposableStore` | Cửa hàng một lần chiến tranh mỏ |
| 10 | `landMineWarStore` | Cửa hàng chiến tranh mỏ |
| 11 | `warCraftStore` | Cửa hàng chiến trận |
| 12 | `mysteryStore` | Cửa hàng hồn tướng / cửa hàng bí ẩn |
| 13 | `tokenStore` | Cửa hàng lệnh bài |
| 14 | `gossipStore` | Cửa hàng thức tỉnh tướng |
| 15 | `chariotStore` | Cửa hàng chiến xa |
| 16 | `GloryStore` | Cửa hàng vinh quang |
| 18 | `CrossServiceArena` | Cửa hàng đấu trường liên server |
| 19 | `CrossServiceNationTask` | Cửa hàng nhiệm vụ quốc gia liên server |
| 20 | `CrossServiceNationTaskET` | Cửa hàng hồn đặc biệt liên server |
| 21 | `HeroStarStore` | Cửa hàng sao tướng |
| 22 | `ArenaCelebrateStore` | Cửa hàng lễ mừng đấu trường |
| 23 | `GoldSoul` | Cửa hàng hồn vàng |
| 24–28 | `GreenSuits` đến `RedSuits` | Năm cửa hàng phẩm chất trang phục/vật phẩm bói |
| 29 | `Corps` | Cửa hàng quân đoàn |

Không có ID 17 được khai báo. Không suy đoán danh mục còn thiếu từ khoảng trống số này.

`GetTypes(type)` trả về tập tab/danh mục được trình bày cho một điểm vào:
- Một nhóm điểm vào cố định chỉ trả về đúng loại được yêu cầu. Nhóm này gồm chợ đen, thức tỉnh, bí ẩn, chiến trận, cửa hàng một lần hoàng cung, gossip, cửa hàng một lần chiến tranh mỏ, vinh quang, lễ mừng đấu trường và quân đoàn.
- Với `GloryStore`, khi `PlayerData.startServerDay >= 20`, danh mục 20 (`CrossServiceNationTaskET`) được thêm vào. Khi cùng điều kiện ngày này đúng và tính năng `JJXT` được bật, danh mục 23 (`GoldSoul`) cũng được thêm.
- `CrossServiceArena` trả về danh mục 18, 19 và 22.
- Các loại còn lại mặc định trả về loại được yêu cầu, sau đó là `type - 1`.
- Điểm vào `GreenSuits` là trường hợp đặc biệt, trả về danh mục 24, 25, 26, 27 và 28.
- `CheckType` hiện trả về nguyên đầu vào; không lọc hoặc kiểm định gì.

`StoreMgr.SetEnterTypes` lưu kết quả vào `validStoreTypes`. `SwitchShopType` chọn danh mục rồi yêu cầu danh sách. Cửa hàng bí ẩn và sao tướng có thể dùng view mystery chuyên biệt; chế độ dialog mở view dialog chuyên dụng. Vì vậy, điểm vào cửa hàng và danh mục tab là hai khái niệm khác nhau, không nên gộp thành một enum trong Hoa Linh.

Registry danh mục cố gắng trở thành chỉ đọc bằng cách cài `__newindex`. Cơ chế này chỉ chặn thao tác ghi vào khóa chưa tồn tại; khóa đã có vẫn có thể bị ghi đè. Hãy xem bảng client là hằng số theo quy ước, không phải registry bất biến vững chắc.

#### Hợp đồng giao thức quan sát được

`StoreData.lua` định nghĩa các chữ ký request và mẫu tham số có thể thay đổi:

| Thao tác client | Chữ ký mạng | Trường tham số |
|---|---|---|
| Kiểm tra danh sách mua | `store@checkBuyList` | `types` |
| Vào/tải cửa hàng | `store@enterStore` | `type` |
| Mua offer | `store@buyItem` | `storeId`, `num` |
| Làm mới cửa hàng | `store@refresh` | `type` |

Luồng tải danh sách thông thường gửi `store@enterStore` với ID danh mục đã chọn. Khi thành công, client mong đợi:
- `refreshTime`, `canRefresh` và `cost` để hiển thị chức năng làm mới;
- `items`, mỗi hàng có `item` lồng bên trong, mảng `cost`, `storeId`, `boughtTimes`, `maxTimes`, `pass`, `limit`, `hasNum`, `countdownTime` tùy chọn và `chariotNotice` tùy chọn;
- `resource`, một mảng số dư với khóa `type` và `itemId`, cùng `num` và `name`;
- `countdownTime` cấp cao nhất, được truyền vào bước chuẩn hóa item.

Các trường `item` lồng nhau mà client sao chép gồm `itemId`, `type`, `num`, `pic`, `quality`, `name`, `intro`, `introAdditional`, `expireDays`, `price`, `rare` và `heroInfo`. Đây là các kỳ vọng quan sát được của client, không phải cam kết schema server hoàn chỉnh.

Mua hàng gửi `store@buyItem` với `storeId` và `num`. Client xem `UserDefine.MsgRecvOK` là thành công và không đọc payload phản hồi mua hàng trước khi cập nhật cache cục bộ. Refresh gửi `store@refresh` với ID danh mục trong mẫu request danh sách hiện tại; khi thành công, client mong đợi metadata refresh, `items` và `resource`.

Phương thức check-buy-list mong đợi một map phản hồi được khóa theo ID danh mục rồi ánh xạ giá trị theo thứ tự tab hiện tại. Tuy nhiên, `StoreMgr.LoadViewTopButtonInfo` hiện tự tính red-point cục bộ qua `RedPointMgr.GetStoreState("store" .. type)`; lời gọi mạng check-buy-list đã bị comment trong source được kiểm tra. Không được mặc định giao thức check-buy-list đã khai báo đang hoạt động trong đường đi màn hình này.

#### Chuẩn hóa item và lọc phía client

- Các hàng item được chuẩn hóa thành `itemInfo` cùng mảng dòng chi phí `buyInfo` riêng.
- Danh sách hiển thị được lọc qua `CheckStoreItem`, loại các khóa có trong `StoreConstant.GetLimitItems()`. Khi tính năng `JJXT` tắt, client thêm khóa loại trừ `101_5510`.
- Item được sắp xếp theo `storeId` giảm dần.
- Client tạo cờ chung `isShowTimesTip` nếu số lượt mua tối đa khác nhau giữa các offer, hoặc giá trị tối đa chung không phải 1; khi bật cờ, mọi offer hiển thị nhãn số lượt.
- Client đặt `canBuy` bằng phép so sánh `maxTimes ~= boughtTimes`, không phải so sánh lớn hơn hoặc bằng.
- `GetLeftBuyNumByIdx` trả về `maxTimes - boughtTimes`, ngoại trừ `maxTimes == 0` được xem là còn một lượt mua. Đây là hành vi trình bày phía client; ý nghĩa số 0 và quy tắc không giới hạn/mua một lần cần server xác nhận.

#### Chuyển trạng thái mua và làm mới

1. `StoreMgr.TryToBuyItemByIndex` kiểm tra số lượt còn lại được tính cục bộ.
2. Hàm gọi `StoreData.CheckValidByIndex` để so sánh từng dòng chi phí với số dư resource trong cache. Một số danh mục có luồng UI riêng cho phép chọn số lượng.
3. `StoreMgr.Buy` lấy `storeId` của hàng được chọn, đặt `num` (mặc định 1), xếp callback vào hàng đợi rồi gọi `LoadBuyData`.
4. Khi trạng thái mạng thành công, `LoadBuyData` gọi `UpdateBoughtData` với số lượng yêu cầu. Client tăng `boughtTimes`, có thể tăng `hasNum` theo số lượng vật phẩm mỗi offer, tính lại `canBuy` và trừ từng dòng chi phí nhân với số lượng mua khỏi số dư resource trong cache.
5. Manager cập nhật lại phần trình bày item/tiền tệ liên quan. Mua ở cửa hàng token thay vào đó tải lại toàn bộ danh sách.
6. Refresh kiểm tra `canRefresh` trong cache, so sánh số dư kim cương với chi phí refresh trong cache và có thể hiện hộp thoại xác nhận. Phản hồi server thay thế metadata refresh, item và số dư resource.

Đây là cập nhật cache lạc quan ở client sau khi nhận trạng thái thành công. Nó không chứng minh thứ tự giao dịch phía server, định dạng cấp vật phẩm, cơ chế idempotency hay khả năng phản hồi thất bại một phần.

#### Rủi ro tính đúng đắn quan sát được ở client

- `SetRequestParams` sửa các bảng tham số request dùng chung ở cấp module và không xóa trường cũ trước khi áp dụng trường mới. Giá trị danh mục và số lượng mua có thể tồn tại giữa các lần gọi hoặc instance data manager. Server/client mới nên tạo request bất biến mới cho mỗi thao tác.
- `SetRequestParams` truy cập `requestInfos[params.name]` mà không kiểm tra operation có tồn tại; tên không hợp lệ có thể gây lỗi dereference nil.
- `CheckValidByIndex` chỉ chuyển kết quả thành thiếu tài nguyên khi tìm thấy dòng resource khớp nhưng số dư không đủ. Không có dòng resource khớp thì không bị từ chối rõ ràng. Override đặc biệt cho kim cương/vàng kiểm tra `data.name` trên wrapper row thay vì `data.itemInfo.name` đã chuẩn hóa, nên override dự kiến có thể không chạy.
- Kiểm tra khả năng chi trả chỉ trừ chi phí một đơn vị, trong khi luồng mua có thể yêu cầu nhiều hơn một đơn vị. Hàm này không chứng minh được kiểm tra chi phí theo số lượng.
- `GetLeftBuyNumByIdx` và `canBuy` dựa trên bộ đếm cache client, không thể thực thi giới hạn mua khi có giao dịch đồng thời.
- `UpdateBoughtData` giả định `item_idx`, `itemDatas`, `costDatas` và các dòng chi phí còn hợp lệ khi callback chạy. Phản hồi cũ hoặc request chồng lấn có thể làm sai giả định.
- `RefreshData` tái sử dụng danh mục từ mẫu request danh sách có thể thay đổi. Đây là lý do khác để cô lập trạng thái request theo từng thao tác.
- Client xem trạng thái truyền tải thành công là đủ để sửa bộ đếm và chi phí; trong phương thức này không đối soát số dư sau mua có thẩm quyền hoặc vật phẩm được cấp từ payload phản hồi.

Đây là phát hiện dịch ngược về client cũ, không phải khuyến nghị tái tạo hành vi đó.

**Yêu cầu cho Hoa Linh:**
- Định nghĩa registry `StoreCategory` chuẩn hóa với quan hệ rõ ràng giữa `entryPoint` và `tabCategory`, feature gate, điều kiện ngày server và thứ tự xác định. Tránh suy luận danh mục bằng số học như `type - 1`.
- Định nghĩa các bản ghi có kiểu `StoreOffer`, `StoreOfferCostLine`, `StoreOfferRewardLine`, `PurchaseLimitPolicy`, `StoreSchedule` và `StoreRefreshPolicy`. Chỉ giữ ID cũ làm định danh nguồn/import.
- Tạo mỗi API request từ DTO mới, kiểm tra schema nghiêm ngặt; không tái sử dụng mẫu tham số có thể thay đổi giữa các request.
- API mua phải kiểm tra offer còn hiệu lực, điều kiện, giới hạn số lượng, mọi dòng chi phí, tồn kho và giới hạn áp dụng ở server. Trừ chi phí, trao thưởng, cập nhật bộ đếm và ghi sổ giao dịch trong một transaction database.
- Yêu cầu idempotency key cho mỗi lần thử mua. Đảm bảo tính duy nhất tại ranh giới transaction để tránh tính phí/trao thưởng trùng khi retry.
- Lưu chính xác version offer/config, đơn giá, số lượng, khoản trừ theo tiền tệ, phần thưởng, người chơi, server và kết quả giao dịch.
- Trả về purchase receipt có thẩm quyền gồm số dư sau giao dịch, phần thưởng đã cấp, bộ đếm mua cập nhật và trạng thái giới hạn/tồn kho. Client phải đối soát theo receipt thay vì tự tổng hợp trạng thái có thẩm quyền.
- Mô hình hóa refresh thành transaction riêng do server quyết định, với loại tiền, chi phí, điều kiện, cửa sổ reset và bộ đếm refresh tường minh. Cờ `canRefresh` phía client chỉ mang tính tham khảo.
- Bổ sung test cho trạng thái danh mục cũ, thiếu dòng tiền tệ, chi phí nhiều loại tiền, mua số lượng lớn hơn một, hai người cùng mua slot cuối, idempotency key trùng, tranh chấp giới hạn refresh và thay đổi config khi giao dịch đang chạy.

**Bằng chứng còn bỏ ngỏ:**
- Code client không chứng minh `maxTimes == 0` nghĩa là không giới hạn, mua một lần hay hành vi đặc biệt do server định nghĩa.
- Chu kỳ reset và ngữ nghĩa của `refreshTime`, `canRefresh`, `countdownTime` cần handler server và kiểm tra view cửa hàng.
- Ý nghĩa chính xác của `pass`, `limit`, `hasNum`, `price` và `times` vẫn chưa đầy đủ.
- Không thể xác lập kiểm tra phía server, kiểm soát đồng thời, tính nguyên tử, retry/idempotency và trao thưởng chỉ từ consumer client.
- Điều kiện động của danh mục cửa hàng là quy tắc trình bày quan sát được phía client; phải truy vết riêng điều kiện đủ tư cách và khả năng bán phía server.

### 14.7. Truy vết view cửa hàng: chế độ trình bày, chọn số lượng và lỗi phía client

**Nguồn:** `StoreView.lua`, `StoreDialogView.lua`, `StoreMysteryView.lua`, `StoreBuyNumCheckView.lua`, `StoreMgr.lua`, `StoreData.lua` và `StoreConstant.lua`.

#### Chế độ trình bày và định tuyến

Store manager chọn một trong ba chế độ:

- **Cửa hàng tiêu chuẩn:** `StoreView` hiển thị khung vật phẩm cuộn ngang, tab danh mục, chỉ báo chấm đỏ, dòng tiền tệ, điều khiển refresh, nhãn giới hạn mua và trạng thái đã bán hết/bị khóa.
- **Cửa hàng dạng dialog:** `StoreDialogView` hiển thị cửa hàng bên trong hộp thoại. Nó hỗ trợ callback `item_func` được inject; nếu có, callback nhận chỉ số item bắt đầu từ 0, dữ liệu hàng đã chuẩn hóa, UI control và instance view, rồi thay thế renderer mặc định.
- **Cửa hàng bí ẩn / sao tướng:** `StoreMysteryView` được chọn cho danh mục 12 (`mysteryStore`) và 21 (`HeroStarStore`) khi không có override view tường minh. Nó dùng layout sáu ô riêng và đọc thêm trường từ phản hồi danh sách thô được giữ trong `refreshData._data`.

Chế độ trình bày không phải bản thân danh mục cửa hàng. Dialog mode cũng có thể được mở qua `OpenDialogStoreView`, còn mystery view chuyên biệt được chọn theo danh mục trong `StoreMgr.Start`.

#### Trình bày item tiêu chuẩn và dialog

Cả renderer tiêu chuẩn và dialog đều tiêu thụ cấu trúc `itemInfo` và `buyInfo` đã chuẩn hóa:

- ID, tên, phẩm chất, icon và metadata mô tả item được render từ `itemInfo`.
- View tiêu chuẩn có thể hiển thị một hoặc hai dòng chi phí. Renderer dialog mặc định dùng dòng chi phí đầu tiên.
- `pass` quyết định item có được trình bày là đủ điều kiện hay không; khi false, UI hiển thị nội dung `limit` do server cung cấp và vô hiệu hóa/chặn thao tác mua thông thường.
- `maxTimes` và `boughtTimes` điều khiển nhãn số lượt còn lại và trạng thái hết hàng. Giá trị tối đa bằng 0 sẽ ẩn nhãn đếm ở các view này.
- Một số item theo danh mục có `chariotNotice`; view tiêu chuẩn có thể hiện xác nhận trước khi tiếp tục và lưu callback xác nhận dùng một lần.
- View tiêu chuẩn và dialog dùng quy ước nhãn item, cách trình bày đã bán hết hơi khác nhau. Đây là khác biệt trình bày, không chứng minh quyền quyết định mua khác nhau.

View tiêu chuẩn có nút mua trực tiếp tường minh cho một nhóm danh mục; các danh mục khác dùng đường đăng ký click vào thông tin item. Danh sách danh mục có nút trực tiếp không trùng với danh sách danh mục mở bộ chọn số lượng trong `StoreMgr.TryToBuyItemByIndex`. Đặc biệt, `ArenaCelebrateStore` nằm trong danh sách mở bộ chọn số lượng của manager nhưng không nằm trong danh sách nút trực tiếp của view tiêu chuẩn. Hãy xem đây là các quy tắc định tuyến UI riêng, không phải một bản đồ capability danh mục chuẩn duy nhất.

#### Quy trình chọn số lượng

`StoreMgr.TryToBuyItemByIndex` mở `StoreBuyNumCheckView` cho các danh mục:

- `landMineWarStore` (10)
- `gossipStore` (14)
- `GloryStore` (16)
- `CrossServiceArena` (18)
- `CrossServiceNationTask` (19)
- `CrossServiceNationTaskET` (20)
- `chariotStore` (15)
- `GoldSoul` (23)
- `ArenaCelebrateStore` (22)
- Các cửa hàng trang phục 24–28

Với các danh mục này, manager sao chép item đã chọn và các dòng resource toàn cục, sau đó tạo mảng `prices` theo từng item từ các dòng chi phí `buyInfo` của offer. Dialog số lượng nhận offer, dòng chi phí, callback sau mua và callback request cuối cùng gọi `StoreMgr.Buy(index, num, callback)`. Danh mục khác gọi `StoreMgr.Buy(index)`, mặc định số lượng là 1.

`StoreBuyNumCheckView` tính số lượng tối đa ở client bằng cách lấy giá trị nhỏ nhất trong số lượng có thể mua theo từng dòng chi phí:
- Với kim cương và vàng, nó đọc số dư hiện tại qua `ValueModify`.
- Với tài nguyên khác, nó đọc số dư khớp được sao chép vào `cost_info`.
- Nó chia số dư cho đơn giá tương ứng, làm tròn xuống, lấy giá trị nhỏ nhất và giới hạn ở `MAX_BUY_NUM` nếu giá trị này lớn hơn 0.
- `MAX_BUY_NUM` được khởi tạo từ `item_info.limit` hoặc, nếu không có, từ `item_info.maxTimes`.

Thanh trượt và tổng giá hiển thị là phép tính phía client, không phải kiểm tra mua hàng có thẩm quyền. Request thực tế vẫn gửi `storeId` và `num` đến endpoint mua hàng.

#### Hành vi cửa hàng bí ẩn và sao tướng

View chuyên biệt tiêu thụ các trường phản hồi thô bổ sung ngoài mô hình item/resource đã chuẩn hóa:

- `items`: tối đa sáu offer hiển thị, mỗi offer có `item` lồng bên trong, `cost`, `boughtTimes`, `maxTimes` và các cờ quan sát được như `hasFriendShip`, `inFormation`, `isMustNeed`.
- `freeFreshTimes` và `freeFreshMaxTimes`: bộ đếm lượt làm mới miễn phí.
- `leftCount`: số lượt refresh còn lại trong giao diện cửa hàng bí ẩn.
- `freshCoin`: giá trị trình bày token/tiền tệ refresh.
- `leftAddTime`: đếm ngược đến lần tải lại theo thời gian; khi hết hạn, view yêu cầu tải lại danh sách cửa hàng.
- `resource`: số dư tiền tệ cửa hàng hiển thị.

Mystery view theo dõi riêng offer có tướng và offer được đánh dấu đang nằm trong đội hình. Trước khi refresh, nó có thể hiển thị các xác nhận tuần tự cảnh báo cơ hội tướng/vật phẩm có thể bị bỏ qua. Đây là UX phía client; điều kiện đủ tư cách và kết quả refresh phía server vẫn chưa được xác minh.

Xử lý mua của cửa hàng bí ẩn khác luồng thông thường:
- Manager ghi đè kết quả kiểm tra khả năng chi trả cục bộ cho danh mục 12.
- Nút item áp dụng helper giới hạn chi tiêu kim cương nếu dòng chi phí đầu tiên là kim cương, sau đó đi vào manager mua hàng chung.
- Sau khi mua thành công, mystery view hiển thị phần thưởng và tải lại danh sách.
- Cửa hàng sao tướng dùng lại mystery view nhưng thay tiền tệ/icon/văn bản và ẩn một số điều khiển refresh riêng của mystery.

Code client không xác lập các cờ này có thẩm quyền hay không, lượt refresh miễn phí bị tiêu thụ thế nào hoặc server chọn offer thay thế ra sao.

#### Refresh và trình bày sau mua

View tiêu chuẩn và dialog hiển thị chi phí refresh, bộ đếm thời gian và cờ `canRefresh` do server cung cấp. View tiêu chuẩn ẩn refresh cho một số danh mục, gồm vinh quang, đấu trường liên server, hồn đặc biệt và hồn vàng. View dialog có phần trình bày refresh đơn giản hơn. Mystery view có luồng đếm ngược và xác nhận refresh riêng.

Sau khi mua thông thường thành công, `StoreMgr.RefreshBuyNum` yêu cầu view đang hoạt động vẽ lại hàng item và tiền tệ. Mua ở cửa hàng token kích hoạt tải lại toàn bộ danh sách. Mua ở mystery store hiển thị phần thưởng đơn giản rồi tải lại danh sách. Các callback này đồng bộ phần trình bày; data manager nền vẫn thực hiện cập nhật cache client như mục 14.6.

#### Lỗi client đã xác nhận và rủi ro tính đúng đắn

Các vấn đề sau nhìn thấy trực tiếp trong source client đã kiểm tra:

1. **Refresh tiền tệ của dialog tham chiếu biến chưa định nghĩa.** `StoreDialogView:ShowCurrencyByNum(data)` chọn `data[1]`, nhưng ghi `num` vào label mà không định nghĩa biến này. Callback sau mua thông thường gọi phương thức với các dòng tiền tệ đã cập nhật, do đó đường hiển thị tiền tệ dialog bị lỗi.
2. **Bộ chọn số lượng không thực thi giới hạn tối đa đã cấu hình trong setter.** `GetCanBuyNum` tính và giới hạn `can_buy_num`, nhưng `SetBuyNum_` có đoạn clamp `MAX_BUY_NUM` đã bị comment. `Buy_` chỉ kiểm tra số lượng chọn so với `can_buy_num`. Vì vậy, giới hạn client không được thực thi nhất quán tại ranh giới setter thanh trượt.
3. **Kiểm tra khả năng mua theo số lượng chỉ phục vụ trình bày.** Dialog số lượng tính số lượng có thể mua từ số dư cục bộ và đơn giá. Phương thức chung `CheckValidByIndex` chỉ kiểm tra một đơn vị; server phải kiểm tra toàn bộ số lượng yêu cầu và mọi dòng chi phí.
4. **Callback số lượng có một định danh đáng ngờ.** Callback hoàn tất cục bộ gọi `self.callback(item_type, special_item_type, item_id, num, self.args_back)`; `special_item_type` không được định nghĩa trong phạm vi đã kiểm tra của view này. Callback cửa hàng được inject hiện tại có thể bỏ qua đối số thừa, nhưng hợp đồng callback mặc định không đáng tin cậy.
5. **Render resource của dialog giả định có ít nhất một hàng.** Cả dialog và view tiêu chuẩn đều đọc hàng resource đầu tiên khi render refresh mà không có guard cho mảng rỗng. Refresh tiền tệ dialog còn có lỗi biến chưa định nghĩa nêu trên.
6. **Mystery view giả định phản hồi có cấu trúc chuyên biệt.** Nó truy cập trực tiếp các trường như `freeFreshTimes`, `leftCount`, `items` và `resource[1]`. Payload thiếu hoặc một phần có thể làm hỏng render nếu hợp đồng server không bảo đảm các trường này.

Đây là lỗi triển khai hoặc giả định của client. Chúng không chứng minh server chấp nhận giao dịch không hợp lệ hoặc xử lý sai tiền tệ.

**Yêu cầu cho Hoa Linh:**
- Mô hình hóa chế độ trình bày riêng với danh mục cửa hàng; cung cấp capability tường minh theo từng danh mục như chọn số lượng, refresh, giá nhiều loại tiền, renderer item tùy chỉnh và cảnh báo đặc biệt.
- Dùng một DTO offer có kiểu thống nhất cho view tiêu chuẩn/dialog, cùng DTO phản hồi riêng cho mystery store gồm bộ đếm refresh, timer, cờ đặc biệt và layout sáu ô.
- Chỉ xem số lượng có thể mua và số lượt còn lại do client tính là gợi ý. Server phải nguyên tử kiểm tra số lượng yêu cầu, mọi đơn giá, tổng chi phí, điều kiện, inventory/tồn kho và giới hạn mua.
- Trả về purchase receipt gồm số dư, phần thưởng, bộ đếm và khả năng cung cấp offer có thẩm quyền. Mọi view phải đối soát từ receipt hoặc snapshot có thẩm quyền được tải lại.
- Kiểm tra danh sách resource rỗng, trường tùy chọn vắng mặt, loại tiền không biết và payload cửa hàng đặc biệt sai định dạng mà không làm UI crash.
- Đưa giới hạn tối đa của bộ chọn số lượng vào phản hồi server và thực thi ở cả UI lẫn transaction server.
- Thay hàng đợi callback bằng request correlation ID hoặc kết quả thao tác tường minh để phản hồi sai thứ tự không refresh nhầm hàng/view.
- Bổ sung test tự động cho từng chế độ trình bày, ánh xạ capability danh mục, tính số lượng với nhiều loại tiền, từ chối giá bằng 0/âm, thực thi số lượng tối đa, thiếu dòng resource, refresh tiền tệ dialog và chuyển trạng thái timer/refresh mystery store.

**Bằng chứng còn bỏ ngỏ:**
- Schema phản hồi server và ý nghĩa có thẩm quyền của `pass`, `limit`, `maxTimes`, `boughtTimes`, `hasNum`, `countdownTime`, `leftCount`, `freeFreshTimes`, `freshCoin` và `leftAddTime`.
- Việc chọn số lượng theo danh mục là quy tắc nghiệp vụ có chủ đích hay chỉ là quyết định định tuyến UI legacy.
- Cách server xử lý số lượng lớn hơn một, giao dịch đồng thời mua slot cuối, retry/idempotency và trừ nhiều loại tiền nguyên tử.
- Quy tắc chính xác để tạo offer mystery store, tiêu thụ lượt refresh miễn phí, cờ cảnh báo và hành vi cửa hàng sao tướng.
- Không rõ lỗi render tiền tệ dialog có bị che khuất bởi cơ chế refresh UI khác trong production hay không.

---

- 2026-12-15: Bổ sung bản dịch mục 14.1–14.7 theo consumer client mới được tải lên, gồm mở khóa tính năng, giao thức nhiệm vụ, định tuyến/dữ liệu cửa hàng, các view cửa hàng và rủi ro phía client.
