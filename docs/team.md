# Phân công và workflow
- TV1: architecture, ISA, top, RF, IMEM, DMEM, GPIO; feature/tv1-architecture.
- TV2: RCA/CLA/ALU/SATADD; feature/tv2-alu.
- TV3: pipeline_core, decoder, hazard/forwarding; feature/tv3-pipeline.
- TV4: verification/regression; feature/tv4-verification.
- TV5: FPGA area/timing, báo cáo so sánh; feature/tv5-performance.
Merge qua develop sau review; main là baseline đã chốt, chưa phải sản phẩm cuối. Không sửa ISA/port nếu chưa thống nhất. Không đưa tài liệu cá nhân hoặc đề gốc lên repo public.
