# Popcnt_ip — IP Đếm số bit 1 (POPCNT) & Vị trí bit 1 đầu tiên/cuối cùng (CLZ, CTZ) 32-bit

Thiết kế và tích hợp IP phần cứng giao tiếp **AXI4-Lite** trên FPGA (Digilent Arty A7-35T + MicroBlaze) thực hiện đồng thời 3 phép toán bit trên từ dữ liệu 32-bit:
- **POPCNT (Population Count):** Đếm tổng số bit `1` (`0..32`).
- **CLZ (Count Leading Zeros):** Đếm số bit `0` liên tiếp tính từ MSB (xác định vị trí bit `1` đầu tiên từ trái sang; trả về `32` nếu đầu vào bằng `0`).
- **CTZ (Count Trailing Zeros):** Đếm số bit `0` liên tiếp tính từ LSB (xác định vị trí bit `1` đầu tiên từ phải sang; trả về `32` nếu đầu vào bằng `0`).

---

## Tài liệu / Video Demo
- **Google Drive:** [Xem file trên Google Drive](https://drive.google.com/file/d/1TXaNsOagRh6lAbtDFb-67tDxGRvJ4pLi/view?usp=sharing)

---

## Cấu trúc thư mục
```text
Popcnt_ip/
├── RTL/
│   ├── popcnt_ip.v                         # Module top-level AXI4-Lite Slave
│   └── popcnt_ip_slave_lite_v1_0_S_AXI.v   # Giao tiếp AXI4-Lite & logic POPCNT/CLZ/CTZ
├── Testbench/
│   └── tb_popcnt_ip.v                      # Testbench mô phỏng AXI4-Lite (10 test case)
├── popcntt/
│   └── src/
│       └── pop_cntt.c                      # Chương trình C chạy trên MicroBlaze (Vitis)
├── .gitignore
└── README.md
```

---

## Thông số phần cứng & Bản đồ thanh ghi (Register Map)
- **Board / FPGA:** Digilent Arty A7-35T (`XC7A35T`)
- **Bộ xử lý:** MicroBlaze Soft Core (`100 MHz`, UART `9600 bps`)
- **Địa chỉ cơ sở (Base Address):** `0x44A00000`

| Offset | Tên thanh ghi | Truy cập | Mô tả |
|--------|---------------|----------|-------|
| `0x00` | `DATA_IN`     | R/W      | Từ dữ liệu đầu vào 32-bit (`slv_reg0`) |
| `0x04` | `POPCNT_OUT`  | R        | Kết quả đếm số bit `1` (`slv_reg1[5:0]`) |
| `0x08` | `CLZ_OUT`     | R        | Kết quả đếm số bit `0` đầu từ MSB (`slv_reg2[5:0]`) |
| `0x0C` | `CTZ_OUT`     | R        | Kết quả đếm số bit `0` cuối từ LSB (`slv_reg3[5:0]`) |

---

## Bộ Test Case kiểm chứng (10/10 PASS)
Cả testbench Verilog (`Testbench/tb_popcnt_ip.v`) và chương trình C trên MicroBlaze (`popcntt/src/pop_cntt.c`) đều kiểm tra 10 mẫu sau:

| STT | `DATA_IN`    | `POPCNT` | `CLZ` | `CTZ` |
|-----|--------------|----------|-------|-------|
| 01  | `0x00000000` | 0        | 32    | 32    |
| 02  | `0xFFFFFFFF` | 32       | 0     | 0     |
| 03  | `0x00000001` | 1        | 31    | 0     |
| 04  | `0x80000000` | 1        | 0     | 31    |
| 05  | `0x00000058` | 3        | 25    | 3     |
| 06  | `0xAAAAAAAA` | 16       | 0     | 1     |
| 07  | `0x55555555` | 16       | 1     | 0     |
| 08  | `0x80000001` | 2        | 0     | 0     |
| 09  | `0x12345678` | 13       | 3     | 3     |
| 10  | `0x0000FFFF` | 16       | 16    | 0     |

---

## Hướng dẫn sử dụng nhanh
1. **Mô phỏng RTL:** Thêm `RTL/popcnt_ip.v`, `RTL/popcnt_ip_slave_lite_v1_0_S_AXI.v` và `Testbench/tb_popcnt_ip.v` vào Vivado Simulator (hoặc công cụ mô phỏng Verilog) và chạy Behavioral Simulation.
2. **Chạy trên FPGA (Vitis):** Tạo project phần cứng Vivado tích hợp `popcnt_ip` tại địa chỉ `0x44A00000`, xuất `.xsa` sang Vitis, tạo Empty Application và thêm `popcntt/src/pop_cntt.c` để build và quan sát kết quả qua UART.
