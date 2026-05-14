# 告诉编译器，当前目录是 include 搜索路径
+incdir+.

# 1. 设计文件
dut.sv

# 2. 基础定义（无依赖，先编译）
my_if.sv
my_transaction.sv

# 3. 叶节点组件（依赖 transaction 和 if）
my_driver.sv
my_monitor.sv
my_model.sv
my_scoreboard.sv
my_sequencer.sv
my_sequence.sv

# 4. 容器组件（依赖叶节点）
my_agent.sv
my_env.sv
base_test.sv

# 5. 顶层（依赖所有）
top_tb.sv

