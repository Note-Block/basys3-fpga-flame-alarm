//显示顶层与led驱动

module ui (
    input wire clk,
    input wire rst_high,

    //系统状态
    input wire [1:0] env_status,    //环境：2'b01-正常  2'b10-预警  2'b11-报警
    input wire [1:0] edit_status,   //修改：2'b00-未修改  2'b10-烟阈修改  2'b11-温阈修改

    //传感器
    input wire [3:0] cur_temp_tens,
    input wire [3:0] cur_temp_ones,
    input wire [3:0] cur_smoke_tens,
    input wire [3:0] cur_smoke_ones,

    //设定的阈值
    input wire [3:0] set_temp_tens,
    input wire [3:0] set_temp_ones,
    input wire [3:0] set_smoke_tens,
    input wire [3:0] set_smoke_ones,

    //数码管与led输出
    output wire [3:0] an,           //位
    output wire [7:0] seg,          //段
    output wire [15:0] led
);
    //数码管每秒切换 00:烟雾, 01:温度, 10:状态
    reg [26:0] timer_1s;
    reg [1:0]  page_sel;
    always @(posedge clk or posedge rst_high) begin
        if (rst_high) begin
            timer_1s <= 27'd0;
            page_sel <= 2'b00;
        end else begin
            if (timer_1s >= 27'd99_999_999) begin
                timer_1s <= 27'd0;
                if (page_sel >= 2'b10) page_sel <= 2'b00;
                else page_sel <= page_sel + 1'b1;
            end else begin
                timer_1s <= timer_1s + 1'b1;
            end
        end
    end


    reg [22:0] timer_50ms;
    reg [3:0]  duty_cnt_50ms;
    always @(posedge clk or posedge rst_high) begin
        if (rst_high) begin
            timer_50ms    <= 23'd0;
            duty_cnt_50ms <= 4'd0;
        end else begin
            if (timer_50ms >= 23'd499_999) begin
                timer_50ms <= 23'd0;
                if (duty_cnt_50ms >= 4'd9) duty_cnt_50ms <= 4'd0;
                else duty_cnt_50ms <= duty_cnt_50ms + 1'b1;
            end else begin
                timer_50ms <= timer_50ms + 1'b1;
            end
        end
    end


    wire blink_warn_en = (duty_cnt_50ms < 4'd8); //亮:灭 = 8:2
    wire blink_alrm_en = (duty_cnt_50ms < 4'd6); //亮:灭 = 6:4


    reg [19:0] timer_100ms;
    reg [3:0]  duty_cnt_100ms;
    always @(posedge clk or posedge rst_high) begin
        if (rst_high) begin
            timer_100ms    <= 20'd0;
            duty_cnt_100ms <= 4'd0;
        end else begin
            if (timer_100ms >= 20'd999_999) begin
                timer_100ms <= 20'd0;
                if (duty_cnt_100ms >= 4'd9) duty_cnt_100ms <= 4'd0;
                else duty_cnt_100ms <= duty_cnt_100ms + 1'b1;
            end else begin
                timer_100ms <= timer_100ms + 1'b1;
            end
        end
    end

    wire blink_edit_en = (duty_cnt_100ms < 4'd8); //亮:灭 = 8:2


    reg [3:0] smg_t_tens, smg_t_ones;
    reg [3:0] smg_s_tens, smg_s_ones;
    reg [1:0] smg_status_code;
    reg [1:0] smg_sel_mode;

    always @(*) begin
        //默认清零
        smg_t_tens = 4'd0; smg_t_ones = 4'd0;
        smg_s_tens = 4'd0; smg_s_ones = 4'd0;
        smg_status_code = 2'b00;
        smg_sel_mode    = 2'b00;

        //优先阈值修改状态
        if (edit_status == 2'b10) begin
            //烟阈修改：只显烟阈
            smg_s_tens   = set_smoke_tens;
            smg_s_ones   = set_smoke_ones;
            smg_sel_mode = blink_edit_en ? 2'b10 : 2'b00; //全灭
        end 
        else if (edit_status == 2'b11) begin
            //温阈修改：只显温阈
            smg_t_tens   = set_temp_tens;
            smg_t_ones   = set_temp_ones;
            smg_sel_mode = blink_edit_en ? 2'b01 : 2'b00; //全灭
        end 
        else begin
            // 正常 预警 报警状态：烟雾 -> 温度 -> 状态 循环显示
            case (page_sel)
                2'b00: begin // 显示烟雾
                    smg_s_tens   = cur_smoke_tens;
                    smg_s_ones   = cur_smoke_ones;
                    smg_sel_mode = 2'b10;
                end
                
                2'b01: begin // 显示温度
                    smg_t_tens   = cur_temp_tens;
                    smg_t_ones   = cur_temp_ones;
                    smg_sel_mode = 2'b01;
                end
                
                2'b10: begin // 显示状态
                    smg_status_code = env_status;
                    if (env_status == 2'b01) begin // 正常
                        smg_sel_mode = 2'b11;
                    end 
                    else if (env_status == 2'b10) begin // 预警
                        smg_sel_mode = blink_warn_en ? 2'b11 : 2'b00;
                    end 
                    else if (env_status == 2'b11) begin // 报警
                        smg_sel_mode = blink_alrm_en ? 2'b11 : 2'b00;
                    end
                end
                
                default: smg_sel_mode = 2'b00;
            endcase
        end
    end

    smgTop u_smg_driver (
        .clk(clk),
        .btnC(rst_high),
        .temp_10(smg_t_tens),
        .temp_1(smg_t_ones),
        .smoke_10(smg_s_tens),
        .smoke_1(smg_s_ones),
        .status_code(smg_status_code),
        .sel_mode(smg_sel_mode),
        .an(an),
        .seg(seg)
    );


    ledEngine u_led_engine (
        .clk(clk),
        .rst_high(rst_high),
        .env_status(env_status),
        .led_out(led)
    );

endmodule



module ledEngine (
    input wire clk,
    input wire rst_high,

    input wire [1:0] env_status,    //01-正常, 10-预警, 11-报警
    output reg [15:0] led_out
);


    //正常状态 跑马灯
    reg [22:0] timer_marquee;
    reg [3:0]  marquee_index;

    always @(posedge clk or posedge rst_high) begin
        if (rst_high) begin
            timer_marquee <= 23'd0;
            marquee_index <= 4'd0;
        end else if (env_status == 2'b01) begin
            if (timer_marquee >= 23'd6_249_999) begin
                timer_marquee <= 23'd0;
                marquee_index <= marquee_index + 1'b1; // 0~15 自动溢出循环
            end else begin
                timer_marquee <= timer_marquee + 1'b1;
            end
        end
    end


    //预警状态 扩散
    reg [25:0] timer_diffuse;
    reg [3:0]  diffuse_state;

    always @(posedge clk or posedge rst_high) begin
        if (rst_high) begin
            timer_diffuse <= 26'd0;
            diffuse_state <= 4'd0;
        end else if (env_status == 2'b10) begin
            if (timer_diffuse >= 26'd9_999_999) begin
                timer_diffuse <= 26'd0;
                if (diffuse_state >= 4'd15) diffuse_state <= 4'd0;
                else diffuse_state <= diffuse_state + 1'b1;
            end else begin
                timer_diffuse <= timer_diffuse + 1'b1;
            end
        end
    end


    //报警状态 闪烁
    reg [22:0] timer_alrm_flash;
    reg        alrm_blink_reg;

    always @(posedge clk or posedge rst_high) begin
        if (rst_high) begin
            timer_alrm_flash <= 23'd0;
            alrm_blink_reg   <= 1'b0;
        end else if (env_status == 2'b11) begin
            if (timer_alrm_flash >= 23'd4_999_999) begin
                timer_alrm_flash <= 23'd0;
                alrm_blink_reg   <= ~alrm_blink_reg;
            end else begin
                timer_alrm_flash <= timer_alrm_flash + 1'b1;
            end
        end
    end


    //输出
    always @(*) begin
        case (env_status)
            2'b01: begin // 正常 跑马灯
                led_out = (16'b0000_0000_0000_0001 << marquee_index);
            end

            2'b10: begin // 预警 扩散
                case (diffuse_state)

                    4'd0:  led_out = 16'b0000_0001_1000_0000;
                    4'd1:  led_out = 16'b0000_0011_1100_0000; 
                    4'd2:  led_out = 16'b0000_0111_1110_0000;
                    4'd3:  led_out = 16'b0000_1111_1111_0000;
                    4'd4:  led_out = 16'b0001_1111_1111_1000;
                    4'd5:  led_out = 16'b0011_1111_1111_1100;
                    4'd6:  led_out = 16'b0111_1111_1111_1110; 
                    4'd7:  led_out = 16'b1111_1111_1111_1111; 
                    4'd8:  led_out = 16'b1111_1110_0111_1111; 
                    4'd9:  led_out = 16'b1111_1100_0011_1111;
                    4'd10: led_out = 16'b1111_1000_0001_1111;
                    4'd11: led_out = 16'b1111_0000_0000_1111;
                    4'd12: led_out = 16'b1110_0000_0000_0111;
                    4'd13: led_out = 16'b1100_0000_0000_0011;
                    4'd14: led_out = 16'b1000_0000_0000_0001;
                    4'd15: led_out = 16'b0000_0000_0000_0000;
                    
                    default: led_out = 16'b0000_0000_0000_0000;
                endcase
            end
            2'b11: begin // 报警 闪烁
                led_out = alrm_blink_reg ? 16'hFFFF : 16'h0000;
            end

            default: led_out = 16'h0000;
        endcase
    end

endmodule