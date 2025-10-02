#include "soc_emu_gpio.h"
#include "soc_uart.h"

char wr_buffer[256] = "";

// Función para imprimir un número en hexadecimal por UART
void uart_puthex(uint32_t value) {
    char hex[11];
    hex[0] = '0';
    hex[1] = 'x';
    for (int i = 0; i < 8; i++) {
        int nibble = (value >> ((7 - i) * 4)) & 0xF;
        hex[2 + i] = (nibble < 10) ? ('0' + nibble) : ('A' + nibble - 10);
    }
    hex[10] = '\0';
    uart_puts(hex);
    uart_puts("\n\r");
}

void delay(volatile uint32_t count) {
    while (count--) {
        __asm__ volatile("nop");
    }
}

void main(void) {
    volatile int32_t sw_value = 1;   // corregido: antes era uint32_t

    emu_gpio_init();
    uart_init(115200); // Inicializar UART

    emu_gpio_write_port(sw_value);
    uart_puts("GPIO State: ");
    uart_puthex((uint8_t)sw_value);

    uart_puts("Press u key to increment the counter\n");
    uart_puts("Press d key to decrement the counter\n");
    uart_puts("Press ctrl+a c to exit qemu\n");

    while (1) {
        while (uart_tstc()) {  // Verificar si hay datos disponibles
            char c = uart_getc();  // Leer carácter
            if (c == 'u') {
                sw_value++;  // Incrementar con 'u'
            } else if (c == 'd') {
                sw_value--;  // Decrementar con 'd'
            }

            if (sw_value > 0xFF) {  // Limitar a 8 bits
                sw_value = 0xFF;
            }
            if (sw_value < 0) {
                sw_value = 0;
            }

            emu_gpio_write_port(sw_value);  // Escribir en LEDs
            uart_puts("GPIO State: ");
            uart_puthex((uint8_t)sw_value);
        }
    }
}
