//阈值与现值对比模块

module judge (
    //现值
    input wire [7:0] cur_smoke,   //烟 0 - 99
    input wire [7:0] cur_temp,    //温 0 - 99
    input wire ir_signal,         //红外 低触发

    //动态设定阈值
    input wire [7:0] smoke_threshold,  // 烟阈 0 - 99
    input wire [7:0] temp_threshold,   // 温阈 0 - 99

    //系统工作状态
    //2'b01-正OKAY  2'b10-预警WARN  2'b11-报警ALRM
    output reg [1:0] env_status        
);


    wire smoke_alarm = (cur_smoke > smoke_threshold); // 烟 > 烟阈 触发
    wire temp_alarm  = (cur_temp > temp_threshold);   // 温 > 温阈 触发
    wire ir_alarm    = ~ir_signal;                    // 红外 极性修复： 低触发 -> 高触发


    always @(*) begin
        if (smoke_alarm && temp_alarm && ir_alarm) begin
            env_status = 2'b11; // 全1 报警
        end else if (!smoke_alarm && !temp_alarm && !ir_alarm) begin
            env_status = 2'b01; // 全0 正常
        end else begin
            env_status = 2'b10; // 预警
        end
    end

endmodule