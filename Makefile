TB   ?= tb_uart_loopback
SRCS := rtl/uart_tx.v rtl/uart_rx.v tb/$(TB).v

sim:
	iverilog -g2012 -Wall -s $(TB) -o $(TB).vvp $(SRCS)
	vvp $(TB).vvp

wave: sim
	gtkwave $(TB).vcd &

lint:
	verilator --lint-only -Wall rtl/*.v

clean:
	rm -f *.vvp *.vcd
