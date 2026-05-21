// ADC0832 底层驱动模块
// 读取ADC0832的数据，输出8位结果
module adc0832Driver (
    input wire clk,
    input wire rst_n,         //高复位

    input wire adc_do,        //ADC DO

    output reg adc_cs,        //ADC CS
    output reg adc_clk,       //ADC CL
    output reg adc_di,        //ADC DI

    output reg [7:0] ch0_data,//CH0 0-255
    output reg [7:0] ch1_data //CH1 0-255
);

    parameter REFRESH_MAX = 10_000_000;
    reg [23:0] refresh_cnt;

    reg [7:0] clk_div_cnt;
    reg adc_clk_reg;
    
    always @(posedge clk or posedge rst_n) begin
        if (rst_n) begin
            clk_div_cnt <= 8'd0;
            adc_clk_reg <= 1'b0;
        end else begin
            if (clk_div_cnt == 8'd199) begin
                clk_div_cnt <= 8'd0;
                adc_clk_reg <= ~adc_clk_reg;
            end else begin
                clk_div_cnt <= clk_div_cnt + 1'b1;
            end
        end
    end

    //状态机
    localparam IDLE      = 4'd0,
               CH0_START = 4'd1, //发送 CH0 启动位
               CH0_MUX   = 4'd2, //发送 CH0 通道选择
               CH0_WAIT  = 4'd3, //等待 1 拍
               CH0_READ  = 4'd4, //读取 CH0 数据 8位
               CH1_START = 4'd5, //发送 CH1 启动位
               CH1_MUX   = 4'd6, //发送 CH1 通道选择
               CH1_WAIT  = 4'd7, //等待 1 拍
               CH1_READ  = 4'd8; //读取 CH1 数据 8位

    reg [3:0] state;
    reg [3:0] bit_cnt;   //位计数器
    reg [7:0] shift_reg; //移位寄存器
    reg sample_en;       //采样使能


    always @(posedge clk or posedge rst_n) begin
        if (rst_n) begin
            refresh_cnt <= 24'd0;
            sample_en   <= 1'b0;
        end else begin
            if (refresh_cnt == REFRESH_MAX - 1) begin
                refresh_cnt <= 24'd0;
                sample_en   <= 1'b1;
            end else begin
                refresh_cnt <= refresh_cnt + 1'b1;
                if (state != IDLE) sample_en <= 1'b0; //进入工作后关触发使能
            end
        end
    end

    //状态机驱动
    always @(posedge adc_clk_reg or posedge rst_n) begin
        if (rst_n) begin
            state    <= IDLE;
            adc_cs   <= 1'b1;
            adc_di   <= 1'b0;
            bit_cnt  <= 4'd0;
            shift_reg<= 8'd0;
            ch0_data <= 8'd0;
            ch1_data <= 8'd0;
        end else begin
            case (state)
                IDLE: begin
                    adc_cs <= 1'b1;
                    adc_di <= 1'b0;
                    if (sample_en) begin
                        adc_cs <= 1'b0; // 拉低片选
                        state  <= CH0_START;
                    end
                end
                //CH0 采集
                CH0_START: begin
                    adc_di <= 1'b1;
                    state  <= CH0_MUX;
                end
                CH0_MUX: begin
                    //SGL/DIF = 1 单端模式, ODD/SIGN = 0 选择 CH0
                    if (bit_cnt == 4'd0) begin
                        adc_di  <= 1'b1; 
                        bit_cnt <= bit_cnt + 1'b1;
                    end else begin
                        adc_di  <= 1'b0;
                        bit_cnt <= 4'd0;
                        state   <= CH0_WAIT;
                    end
                end
                CH0_WAIT: begin
                    adc_di <= 1'b1; //释放 DI
                    state  <= CH0_READ;
                end
                CH0_READ: begin
                    shift_reg <= {shift_reg[6:0], adc_do};
                    if (bit_cnt == 4'd7) begin
                        bit_cnt  <= 4'd0;
                        ch0_data <= {shift_reg[6:0], adc_do}; //保存 CH0
                        adc_cs   <= 1'b1;                     //拉高 CS
                        state    <= CH1_START;
                    end else begin
                        bit_cnt <= bit_cnt + 1'b1;
                    end
                end

                //CH1 采集
                CH1_START: begin
                    adc_cs <= 1'b0; //拉低
                    adc_di <= 1'b1;
                    state  <= CH1_MUX;
                end
                CH1_MUX: begin
                    //SGL/DIF = 1 单端模式, ODD/SIGN = 1 选择 CH1
                    if (bit_cnt == 4'd0) begin
                        adc_di  <= 1'b1;
                        bit_cnt <= bit_cnt + 1'b1;
                    end else begin
                        adc_di  <= 1'b1;
                        bit_cnt <= 4'd0;
                        state   <= CH1_WAIT;
                    end
                end
                CH1_WAIT: begin
                    adc_di <= 1'b1;
                    state  <= CH1_READ;
                end
                CH1_READ: begin
                    shift_reg <= {shift_reg[6:0], adc_do};
                    if (bit_cnt == 4'd7) begin
                        bit_cnt  <= 4'd0;
                        ch1_data <= {shift_reg[6:0], adc_do}; //保存 CH1
                        adc_cs   <= 1'b1;                     //拉高 CS
                        state    <= IDLE;
                    end else begin
                        bit_cnt <= bit_cnt + 1'b1;
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end


    always @(*) begin
        adc_clk = (state == IDLE) ? 1'b0 : adc_clk_reg;
    end

endmodule