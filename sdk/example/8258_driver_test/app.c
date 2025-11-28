/********************************************************************************************************
 * @file     app.c 
 *
 * @brief    for TLSR chips
 *
 * @author	 public@telink-semi.com;
 * @date     May. 12, 2018
 *
 * @par      Copyright (c) Telink Semiconductor (Shanghai) Co., Ltd.
 *           All rights reserved.
 *           
 *			 The information contained herein is confidential and proprietary property of Telink 
 * 		     Semiconductor (Shanghai) Co., Ltd. and is available under the terms 
 *			 of Commercial License Agreement between Telink Semiconductor (Shanghai) 
 *			 Co., Ltd. and the licensee in separate contract or the terms described here-in. 
 *           This heading MUST NOT be removed from this file.
 *
 * 			 Licensees are granted free, non-transferable use of the information in this 
 *			 file under Mutual Non-Disclosure Agreement. NO WARRENTY of ANY KIND is provided. 
 *           
 *******************************************************************************************************/
#include "tl_common.h"
#include "drivers.h"


extern void app_timer_test_init(void);

extern void app_i2c_test_init(void);
extern void app_i2c_test_start(void);

extern void app_spi_test_init(void);
extern void app_spi_test_start(void);

extern void app_uart_test_init(void);
extern void app_uart_test_start(void);

extern void app_adc_test_init(void);
extern void app_adc_test_start(void);

extern void app_pwm_test(void);

extern void app_gpio_irq_test_init(void);

extern void app_led_init(void);

extern void test_low_power(void);

extern void app_emi_init(void);
extern void app_rf_emi_test_start(void);

void user_init()
{

// #if (DRIVER_TEST_MODE == TEST_HW_TIMER)

// 	app_timer_test_init();

// #elif (DRIVER_TEST_MODE == TEST_GPIO_IRQ)

// 	app_gpio_irq_test_init();
// 	app_led_init();

// #elif (DRIVER_TEST_MODE == TEST_UART)

// 	app_uart_test_init();

// #elif (DRIVER_TEST_MODE == TEST_IIC)

// 	app_i2c_test_init();

// #elif (DRIVER_TEST_MODE == TEST_SPI)

// 	app_spi_test_init();

// #elif (DRIVER_TEST_MODE == TEST_ADC)

// 	app_adc_test_init();

// #elif (DRIVER_TEST_MODE == TEST_PWM)

// 	app_pwm_test();

// #elif (DRIVER_TEST_MODE == TEST_LOW_POWER)

// 	test_low_power();

// #elif (DRIVER_TEST_MODE == TEST_RF_EMI)

// 	app_emi_init();

// #else


// #endif
	app_i2c_test_init();

	int level = 0xFF;

	// GPIO A
	gpio_set_func(GPIO_PA0, AS_GPIO); gpio_set_output_en(GPIO_PA0, 1); gpio_set_input_en(GPIO_PA0, 0); gpio_write(GPIO_PA0, level);
	gpio_set_func(GPIO_PA1, AS_GPIO); gpio_set_output_en(GPIO_PA1, 1); gpio_set_input_en(GPIO_PA1, 0); gpio_write(GPIO_PA1, level);
	gpio_set_func(GPIO_PA2, AS_GPIO); gpio_set_output_en(GPIO_PA2, 1); gpio_set_input_en(GPIO_PA2, 0); gpio_write(GPIO_PA2, level);
	gpio_set_func(GPIO_PA3, AS_GPIO); gpio_set_output_en(GPIO_PA3, 1); gpio_set_input_en(GPIO_PA3, 0); gpio_write(GPIO_PA3, level);
	gpio_set_func(GPIO_PA4, AS_GPIO); gpio_set_output_en(GPIO_PA4, 1); gpio_set_input_en(GPIO_PA4, 0); gpio_write(GPIO_PA4, level);
	gpio_set_func(GPIO_PA5, AS_GPIO); gpio_set_output_en(GPIO_PA5, 1); gpio_set_input_en(GPIO_PA5, 0); gpio_write(GPIO_PA5, level);
	gpio_set_func(GPIO_PA6, AS_GPIO); gpio_set_output_en(GPIO_PA6, 1); gpio_set_input_en(GPIO_PA6, 0); gpio_write(GPIO_PA6, level);
	gpio_set_func(GPIO_PA7, AS_GPIO); gpio_set_output_en(GPIO_PA7, 1); gpio_set_input_en(GPIO_PA7, 0); gpio_write(GPIO_PA7, level);

	// GPIO B
	gpio_set_func(GPIO_PB0, AS_GPIO); gpio_set_output_en(GPIO_PB0, 1); gpio_set_input_en(GPIO_PB0, 0); gpio_write(GPIO_PB0, level);
	gpio_set_func(GPIO_PB1, AS_GPIO); gpio_set_output_en(GPIO_PB1, 1); gpio_set_input_en(GPIO_PB1, 0); gpio_write(GPIO_PB1, level);
	gpio_set_func(GPIO_PB2, AS_GPIO); gpio_set_output_en(GPIO_PB2, 1); gpio_set_input_en(GPIO_PB2, 0); gpio_write(GPIO_PB2, level);
	gpio_set_func(GPIO_PB3, AS_GPIO); gpio_set_output_en(GPIO_PB3, 1); gpio_set_input_en(GPIO_PB3, 0); gpio_write(GPIO_PB3, level);
	gpio_set_func(GPIO_PB4, AS_GPIO); gpio_set_output_en(GPIO_PB4, 1); gpio_set_input_en(GPIO_PB4, 0); gpio_write(GPIO_PB4, level);
	gpio_set_func(GPIO_PB5, AS_GPIO); gpio_set_output_en(GPIO_PB5, 1); gpio_set_input_en(GPIO_PB5, 0); gpio_write(GPIO_PB5, level);
	gpio_set_func(GPIO_PB6, AS_GPIO); gpio_set_output_en(GPIO_PB6, 1); gpio_set_input_en(GPIO_PB6, 0); gpio_write(GPIO_PB6, level);
	gpio_set_func(GPIO_PB7, AS_GPIO); gpio_set_output_en(GPIO_PB7, 1); gpio_set_input_en(GPIO_PB7, 0); gpio_write(GPIO_PB7, level);

	// GPIO C (pulando C0 e C1)
	gpio_set_func(GPIO_PC2, AS_GPIO); gpio_set_output_en(GPIO_PC2, 1); gpio_set_input_en(GPIO_PC2, 0); gpio_write(GPIO_PC2, level);
	gpio_set_func(GPIO_PC3, AS_GPIO); gpio_set_output_en(GPIO_PC3, 1); gpio_set_input_en(GPIO_PC3, 0); gpio_write(GPIO_PC3, level);
	gpio_set_func(GPIO_PC4, AS_GPIO); gpio_set_output_en(GPIO_PC4, 1); gpio_set_input_en(GPIO_PC4, 0); gpio_write(GPIO_PC4, level);
	gpio_set_func(GPIO_PC5, AS_GPIO); gpio_set_output_en(GPIO_PC5, 1); gpio_set_input_en(GPIO_PC5, 0); gpio_write(GPIO_PC5, level);
	gpio_set_func(GPIO_PC6, AS_GPIO); gpio_set_output_en(GPIO_PC6, 1); gpio_set_input_en(GPIO_PC6, 0); gpio_write(GPIO_PC6, level);
	gpio_set_func(GPIO_PC7, AS_GPIO); gpio_set_output_en(GPIO_PC7, 1); gpio_set_input_en(GPIO_PC7, 0); gpio_write(GPIO_PC7, level);

	// GPIO D
	gpio_set_func(GPIO_PD0, AS_GPIO); gpio_set_output_en(GPIO_PD0, 1); gpio_set_input_en(GPIO_PD0, 0); gpio_write(GPIO_PD0, level);
	gpio_set_func(GPIO_PD1, AS_GPIO); gpio_set_output_en(GPIO_PD1, 1); gpio_set_input_en(GPIO_PD1, 0); gpio_write(GPIO_PD1, level);
	gpio_set_func(GPIO_PD2, AS_GPIO); gpio_set_output_en(GPIO_PD2, 1); gpio_set_input_en(GPIO_PD2, 0); gpio_write(GPIO_PD2, level);
	gpio_set_func(GPIO_PD3, AS_GPIO); gpio_set_output_en(GPIO_PD3, 1); gpio_set_input_en(GPIO_PD3, 0); gpio_write(GPIO_PD3, level);
	gpio_set_func(GPIO_PD4, AS_GPIO); gpio_set_output_en(GPIO_PD4, 1); gpio_set_input_en(GPIO_PD4, 0); gpio_write(GPIO_PD4, level);
	gpio_set_func(GPIO_PD5, AS_GPIO); gpio_set_output_en(GPIO_PD5, 1); gpio_set_input_en(GPIO_PD5, 0); gpio_write(GPIO_PD5, level);
	gpio_set_func(GPIO_PD6, AS_GPIO); gpio_set_output_en(GPIO_PD6, 1); gpio_set_input_en(GPIO_PD6, 0); gpio_write(GPIO_PD6, level);
	gpio_set_func(GPIO_PD7, AS_GPIO); gpio_set_output_en(GPIO_PD7, 1); gpio_set_input_en(GPIO_PD7, 0); gpio_write(GPIO_PD7, level);



}


/////////////////////////////////////////////////////////////////////
// main loop flow
/////////////////////////////////////////////////////////////////////
u32 tick_wakeup;
void main_loop (void)
{
// #if (DRIVER_TEST_MODE == TEST_UART)

// 	app_uart_test_start();

// #elif (DRIVER_TEST_MODE == TEST_IIC)

	app_i2c_test_start();

// #elif (DRIVER_TEST_MODE == TEST_SPI)

// 	app_spi_test_start();

// #elif (DRIVER_TEST_MODE == TEST_ADC)
// 	app_adc_test_start();

// #elif (DRIVER_TEST_MODE == TEST_RF_EMI)

// 	app_rf_emi_test_start();

// #else

// #endif

}




