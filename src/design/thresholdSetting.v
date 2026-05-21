//阈值修改与储存

module thresholdSetting (
    input wire clk,
    input wire rst_high,

    //控制
    input wire val_inc,          // 值加
    input wire val_dec,          // 值减
    input wire [1:0] sel_mode,   // 选择 10:烟雾, 11:温度, 00/01:不选择

    //阈值输出
    output reg [3:0] temp_tens,  // 温阈十
    output reg [3:0] temp_ones,  // 温阈个
    output reg [3:0] smoke_tens, // 烟阈十
    output reg [3:0] smoke_ones,  // 烟阈个

    //二进制阈值输出
    output wire [7:0] bin_temp_threshold,
    output wire [7:0] bin_smoke_threshold

);

    reg [7:0] r_temp_threshold;  //温阈寄存器
    reg [7:0] r_smoke_threshold; //烟阈寄存器

    reg val_inc_d; // 值加延迟一拍寄存器
    reg val_dec_d; // 值减延迟一拍寄存器

    always @(posedge clk or posedge rst_high) begin
        if (rst_high) begin
            val_inc_d <= 1'b0;
            val_dec_d <= 1'b0;
        end else begin
            val_inc_d <= val_inc;
            val_dec_d <= val_dec;
        end
    end

    //下降沿检测
    wire inc_falling = (val_inc_d == 1'b1) && (val_inc == 1'b0);
    wire dec_falling = (val_dec_d == 1'b1) && (val_dec == 1'b0);


    //阈值调整
    always @(posedge clk or posedge rst_high) begin
        if (rst_high) begin
            // 复位
            r_temp_threshold  <= 8'd40; // 温度默认 40
            r_smoke_threshold <= 8'd35; // 烟雾默认 35


        end else begin
            // 根据sel_mode选择
            case (sel_mode)
                2'b10: begin //烟阈
                    if (inc_falling) begin
                        if (r_smoke_threshold < 8'd99) //最高99
                            r_smoke_threshold <= r_smoke_threshold + 1'b1;
                    end else if (dec_falling) begin
                        if (r_smoke_threshold > 8'd0)  //最低0
                            r_smoke_threshold <= r_smoke_threshold - 1'b1;
                    end
                end

                2'b11: begin //温阈
                    if (inc_falling) begin
                        if (r_temp_threshold < 8'd99)  //最高99
                            r_temp_threshold <= r_temp_threshold + 1'b1;
                    end else if (dec_falling) begin
                        if (r_temp_threshold > 8'd0)   //最低0
                            r_temp_threshold <= r_temp_threshold - 1'b1;
                    end
                end

                default: begin
                    // 00 或 01 保持
                    r_temp_threshold  <= r_temp_threshold;
                    r_smoke_threshold <= r_smoke_threshold;
                end
            endcase
        end
    end


    // BCD 输出
    always @(*) begin
        temp_tens  = r_temp_threshold / 4'd10;
        temp_ones  = r_temp_threshold % 4'd10;
        smoke_tens = r_smoke_threshold / 4'd10;
        smoke_ones = r_smoke_threshold % 4'd10;
    end

    assign bin_temp_threshold  = r_temp_threshold;
    assign bin_smoke_threshold = r_smoke_threshold;

endmodule