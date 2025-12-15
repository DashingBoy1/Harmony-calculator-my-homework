@Entry
@Component
struct Index {
  @State display: string = '0'; // 显示屏显示的内容
  @State previousValue: number = 0; // 上一个操作数
  @State currentValue: number = 0; // 当前操作数
  @State operator: string = ''; // 当前运算符
  @State shouldResetDisplay: boolean = false; // 是否应该重置显示屏

  // 处理数字按钮点击
  handleNumber(num: string): void {
    if (this.shouldResetDisplay) {
      this.display = num;
      this.shouldResetDisplay = false;
    } else {
      if (this.display === '0') {
        this.display = num;
      } else {
        this.display += num;
      }
    }
    this.currentValue = parseFloat(this.display);
  }

  // 处理运算符按钮点击
  handleOperator(op: string): void {
    if (this.operator && !this.shouldResetDisplay) {
      this.calculate();
    }
    this.previousValue = this.currentValue;
    this.operator = op;
    this.shouldResetDisplay = true;
  }

  // 执行计算
  calculate(): void {
    if (this.operator === '') {
      return;
    }

    let result: number = 0;
    switch (this.operator) {
      case '+':
        result = this.previousValue + this.currentValue;
        break;
      case '-':
        result = this.previousValue - this.currentValue;
        break;
      case '×':
        result = this.previousValue * this.currentValue;
        break;
      case '÷':
        if (this.currentValue === 0) {
          this.display = '错误';
          this.reset();
          return;
        }
        result = this.previousValue / this.currentValue;
        break;
    }

    // 格式化结果显示
    if (result % 1 === 0) {
      this.display = result.toString();
    } else {
      this.display = result.toFixed(8).replace(/\.?0+$/, '');
    }
    this.currentValue = result;
    this.operator = '';
  }

  // 处理等号
  handleEquals(): void {
    if (this.operator) {
      this.calculate();
      this.shouldResetDisplay = true;
    }
  }

  // 清除所有
  handleClear(): void {
    this.display = '0';
    this.previousValue = 0;
    this.currentValue = 0;
    this.operator = '';
    this.shouldResetDisplay = false;
  }

  // 重置（用于错误后）
  reset(): void {
    this.previousValue = 0;
    this.currentValue = 0;
    this.operator = '';
    this.shouldResetDisplay = false;
  }

  // 处理小数点
  handleDecimal(): void {
    if (this.shouldResetDisplay) {
      this.display = '0.';
      this.shouldResetDisplay = false;
    } else if (!this.display.includes('.')) {
      this.display += '.';
    }
  }

  // 处理退格
  handleBackspace(): void {
    if (this.display.length > 1 && !this.shouldResetDisplay) {
      this.display = this.display.slice(0, -1);
      this.currentValue = parseFloat(this.display) || 0;
    } else {
      this.display = '0';
      this.currentValue = 0;
    }
  }

  build() {
    Column() {
      // 显示屏区域
      Column() {
        Text(this.display)
          .fontSize(64)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .textAlign(TextAlign.End)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .padding({ left: 20, right: 20 })
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.End)
      .backgroundColor('#1C1C1C')
      .padding({ bottom: 20 })

      // 按钮区域
      Column() {
        // 第一行：清除和退格
        Row() {
          CalculatorButton('C', '#A6A6A6', '#000000', false, () => this.handleClear())
          CalculatorButton('⌫', '#A6A6A6', '#000000', false, () => this.handleBackspace())
          CalculatorButton('÷', '#FF9500', '#FFFFFF', false, () => this.handleOperator('÷'))
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.SpaceEvenly)

        // 第二行：7, 8, 9, ×
        Row() {
          CalculatorButton('7', '#333333', '#FFFFFF', false, () => this.handleNumber('7'))
          CalculatorButton('8', '#333333', '#FFFFFF', false, () => this.handleNumber('8'))
          CalculatorButton('9', '#333333', '#FFFFFF', false, () => this.handleNumber('9'))
          CalculatorButton('×', '#FF9500', '#FFFFFF', false, () => this.handleOperator('×'))
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.SpaceEvenly)

        // 第三行：4, 5, 6, -
        Row() {
          CalculatorButton('4', '#333333', '#FFFFFF', false, () => this.handleNumber('4'))
          CalculatorButton('5', '#333333', '#FFFFFF', false, () => this.handleNumber('5'))
          CalculatorButton('6', '#333333', '#FFFFFF', false, () => this.handleNumber('6'))
          CalculatorButton('-', '#FF9500', '#FFFFFF', false, () => this.handleOperator('-'))
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.SpaceEvenly)

        // 第四行：1, 2, 3, +
        Row() {
          CalculatorButton('1', '#333333', '#FFFFFF', false, () => this.handleNumber('1'))
          CalculatorButton('2', '#333333', '#FFFFFF', false, () => this.handleNumber('2'))
          CalculatorButton('3', '#333333', '#FFFFFF', false, () => this.handleNumber('3'))
          CalculatorButton('+', '#FF9500', '#FFFFFF', false, () => this.handleOperator('+'))
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.SpaceEvenly)

        // 第五行：0, ., =
        Row() {
          CalculatorButton('0', '#333333', '#FFFFFF', true, () => this.handleNumber('0'))
          CalculatorButton('.', '#333333', '#FFFFFF', false, () => this.handleDecimal())
          CalculatorButton('=', '#FF9500', '#FFFFFF', false, () => this.handleEquals())
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.SpaceEvenly)
      }
      .width('100%')
      .layoutWeight(3)
      .backgroundColor('#000000')
      .padding({ top: 10, bottom: 10 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
  }
}

// 计算器按钮构建函数（避免自定义组件的装饰器限制）
@Builder
function CalculatorButton(
  text: string,
  bgColor: string,
  textColor: string,
  isZero: boolean,
  onClick: () => void
) {
  Button(text)
    .fontSize(36)
    .fontWeight(FontWeight.Bold)
    .fontColor(textColor)
    .backgroundColor(bgColor)
    .borderRadius(50)
    .width(isZero ? '47%' : '22%')
    .height('80%')
    .onClick(() => {
      onClick();
    })
}