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
