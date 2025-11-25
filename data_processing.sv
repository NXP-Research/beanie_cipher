/* Copyright 2025 NXP
 * This work is licensed under a Creative Commons Attribution-ShareAlike 4.0 International License.
 * You should have received a copy of the license along with this work. 
 * If not, see <https://creativecommons.org/licenses/by-sa/4.0/>.
 *
 */
 module data_processing (
  input  logic              clk,
  input  logic              dec_i,
  input  logic [0:31]       data_i,
  input  logic [0:31]       k_i[`ROUNDS+1],
  output logic [0:31]       data_o
);

  parameter logic [0:15][3:0] G7_sbox = {
    4'h0, 4'h4, 4'h2, 4'hB, 4'hA, 4'hC, 4'h9, 4'h8, 4'h5, 4'hF, 4'hD, 4'h3, 4'h7, 4'h1, 4'h6, 4'hE
  };
  parameter logic [0:15][3:0] G7_sbox_inv = {
    4'h0, 4'hd, 4'h2, 4'hb, 4'h1, 4'h8, 4'he, 4'hc, 4'h7, 4'h6, 4'h4, 4'h3, 4'h5, 4'ha, 4'hf, 4'h9
  };
  parameter logic [0:31][3:0] G7_sbox_uni = {
    4'h0, 4'h4, 4'h2, 4'hB, 4'hA, 4'hC, 4'h9, 4'h8, 4'h5, 4'hF, 4'hD, 4'h3, 4'h7, 4'h1, 4'h6, 4'hE, 
    4'h0, 4'hd, 4'h2, 4'hb, 4'h1, 4'h8, 4'he, 4'hc, 4'h7, 4'h6, 4'h4, 4'h3, 4'h5, 4'ha, 4'hf, 4'h9
  };
  parameter logic [0:15][0:15] M4i4_MDS = {
    {1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1},
    {1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0},
    {1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0},
    {1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b1},
    {1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b1, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0},
    {1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0},
    {1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0},
    {1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b1, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1},
    {1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0},
    {1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0},
    {1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0},
    {1'b0, 1'b1, 1'b1, 1'b1, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1},
    {1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0},
    {1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0},
    {1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1},
    {1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0}
  };
  function automatic logic [0:31] S(logic [0:31] data_i);
  begin
    logic [0:31] data_o;

    for (int i = 0; i < 8; i++) begin
      data_o[4*i+:4] = G7_sbox[data_i[4*i+:4]];
    end

    return data_o;
  end
  endfunction

  function automatic logic [0:31] S_uni(logic dec, logic [0:31] data_i);
  begin
    logic [0:31] data_o;

        for (int i = 0; i < 8; i++) begin
            data_o[4*i+:4] = G7_sbox_uni[{dec, data_i[4*i+:4]}];
        end

    return data_o;
  end
  endfunction

  function automatic logic [0:31] S_inv(logic [0:31] data_i);
  begin
    logic [0:31] data_o;

    for (int i = 0; i < 8; i++) begin
      data_o[4*i+:4] = G7_sbox_inv[data_i[4*i+:4]];
    end

    return data_o;
  end
  endfunction

  function automatic logic [0:31] Rot(logic [0:31] data_i);  
  begin
    return {data_i[ 0: 3], data_i[20:23], data_i[ 8:11], data_i[28:31], data_i[16:19], data_i[ 4: 7], data_i[24:27], data_i[12:15]};
  end
  endfunction

  function automatic logic [0:31] M_MDS(logic [0:31] data_i);
  begin
    logic [0:15] col1_in, col2_in, col1_out, col2_out;

    col1_in = {data_i[ 0:15]};
    col2_in = {data_i[16:31]};

    for (int i = 0; i < 16; i++) begin
      col1_out[i] = 0;
      col2_out[i] = 0;

      for (int j = 0; j < 16; j++) begin
        col1_out[i] = col1_out[i] ^ (M4i4_MDS[i][j] & col1_in[j]);
        col2_out[i] = col2_out[i] ^ (M4i4_MDS[i][j] & col2_in[j]);
      end
    end

    return {col1_out, col2_out};
  end
  endfunction

  function automatic logic [0:31] R(logic [0:31] data);
  begin
    return M_MDS(S(Rot(data)));
  end
  endfunction

  function automatic logic [0:31] R_inv(logic [0:31] data);
  begin
    return S_inv(Rot(M_MDS(data)));
  end
  endfunction

  logic [`ROUNDS:0][0:31] round_data ;
  logic [`ROUNDS:0][0:31] round_key ;
  logic [`ROUNDS:0][0:31] enc_round_key ;
  logic [`ROUNDS:0][0:31] dec_round_key ;
  logic dec;
  assign dec = dec_i;
  always_comb begin
     
    if (`MERGED) begin
      for (int i = 0; i < `ROUNDS+1; i++) begin
        enc_round_key[i] = {32{~dec}} & k_i[i];
        dec_round_key[i] = {32{dec}} & k_i[`ROUNDS-i];
      end
    end
  end

  always_comb
  begin
    
    if (`MERGED) begin
      round_data[0] = dec_round_key[0] ^ data_i;
      round_data[1] = dec_round_key[1] ^ S_uni(dec, Rot(enc_round_key[0] ^ round_data[0]));
      for (int i = 1; i < `ROUNDS; i++) begin
        round_data[i+1] = dec_round_key[i+1] ^ S_uni(dec, Rot(enc_round_key[i] ^ M_MDS(round_data[i])));
      end
      data_o = enc_round_key[`ROUNDS] ^ round_data[`ROUNDS];
    end else if (`DECRYPTION) begin
        round_data[`ROUNDS] = data_i; 
        round_data[`ROUNDS-1] = Rot(S_inv(round_data[`ROUNDS] ^ k_i[`ROUNDS]));
        for (int i = `ROUNDS - 1; i > 0; i--) begin
          round_data[i-1] = R_inv(round_data[i] ^ k_i[i]);
        end
        data_o = round_data[0] ^ k_i[0];
    end else begin
        round_data[0] = data_i;
        for (int i = 0; i < `ROUNDS-1; i++) begin
          round_data[i+1] = R(round_data[i] ^ k_i[i]);
        end
        round_data[`ROUNDS] = Rot(S(round_data[`ROUNDS-1] ^ k_i[`ROUNDS-1]));
        data_o = round_data[`ROUNDS] ^ k_i[`ROUNDS];
    end


  end

endmodule : data_processing
