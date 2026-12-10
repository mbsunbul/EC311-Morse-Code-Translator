`timescale 1ns / 1ps

module mux2(
    input d0,
    input d1,
    input s,
    output y

    );
        wire ns, w1, w2;

    not G1(ns, s);
    and G2(w1, d0, ns);
    and G3(w2, d1, s);
    or  G4(y, w1, w2);

endmodule
