try:
    n = int(input('Введите целое N: '))
    if n < 0:
        print('Ошибка: N должно быть неотрицательным')
    else:
        f, i = 1, 1
        while i <= n:
            f *= i
            i += 1
        print(f'{n}! = {f}')
except ValueError:
    print('Ошибка: требуется целое число')
