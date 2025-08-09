@echo off
REM ToyC编译器构建脚本 (Windows版本)
setlocal enabledelayedexpansion

set "BUILD_TYPE=Release"
set "USE_CMAKE=1"

REM 检查参数
if "%1"=="clean" (
    goto :clean
) else if "%1"=="test" (
    goto :test
) else if "%1"=="help" (
    goto :help
) else if "%1"=="" (
    goto :build
) else if "%1"=="build" (
    goto :build
) else (
    echo [ERROR] 未知参数: %1
    goto :help
)

:build
echo [INFO] 检查构建依赖...

REM 检查g++
where g++ >nul 2>&1
if errorlevel 1 (
    echo [ERROR] g++编译器未找到，请确保安装了MinGW-w64或MSYS2/UCRT64
    exit /b 1
)

REM 检查CMake
where cmake >nul 2>&1
if errorlevel 1 (
    echo [WARNING] CMake未找到，将使用Makefile构建
    set "USE_CMAKE=0"
)

if !USE_CMAKE!==1 (
    call :build_cmake
) else (
    call :build_make
)

if errorlevel 1 (
    echo [ERROR] 构建失败
    exit /b 1
)

echo [SUCCESS] 构建完成！可执行文件: toyc_compiler.exe
goto :eof

:build_cmake
echo [INFO] 使用CMake构建...
if not exist build mkdir build
cd build
cmake .. -G "MinGW Makefiles" -DCMAKE_BUILD_TYPE=%BUILD_TYPE%
if errorlevel 1 (
    echo [ERROR] CMake配置失败
    cd ..
    exit /b 1
)
cmake --build . --parallel
if errorlevel 1 (
    echo [ERROR] CMake构建失败
    cd ..
    exit /b 1
)
copy toyc_compiler.exe ..\ >nul 2>&1
cd ..
echo [SUCCESS] CMake构建完成
goto :eof

:build_make
echo [INFO] 使用Makefile构建...
mingw32-make clean >nul 2>&1
mingw32-make -f complete_makefile -j%NUMBER_OF_PROCESSORS%
if errorlevel 1 (
    echo [ERROR] Makefile构建失败
    exit /b 1
)
echo [SUCCESS] Makefile构建完成
goto :eof

:test
echo [INFO] 运行测试用例...
if not exist toyc_compiler.exe (
    echo [ERROR] 编译器可执行文件不存在，请先构建
    exit /b 1
)

set "test_count=0"
set "pass_count=0"

for %%f in (*.tc) do (
    set /a test_count+=1
    set "tc_file=%%f"
    set "output_file=%%~nf.s"
    
    echo [INFO] 测试: !tc_file!
    toyc_compiler.exe < "!tc_file!" > "!output_file!" 2>nul
    if errorlevel 1 (
        echo   [ERROR] 编译失败: !tc_file!
    ) else (
        echo   [SUCCESS] 编译成功: !output_file!
        set /a pass_count+=1
    )
)

if !test_count!==0 (
    echo [WARNING] 没有找到测试用例文件 (*.tc)
) else (
    echo [INFO] 测试结果: !pass_count!/!test_count! 通过
    if !pass_count!==!test_count! (
        echo [SUCCESS] 所有测试通过！
    ) else (
        echo [WARNING] 部分测试失败
    )
)
goto :eof

:clean
echo [INFO] 清理构建文件...
if exist build rmdir /s /q build
if exist toyc_compiler.exe del toyc_compiler.exe
if exist *.s del *.s
mingw32-make clean >nul 2>&1
echo [SUCCESS] 清理完成
goto :eof

:help
echo ToyC编译器构建脚本 (Windows版本)
echo.
echo 用法: %~nx0 [选项]
echo.
echo 选项:
echo   build    - 构建编译器 (默认)
echo   test     - 运行测试用例
echo   clean    - 清理构建文件
echo   help     - 显示此帮助信息
echo.
echo 示例:
echo   %~nx0 build
echo   %~nx0 test
echo   toyc_compiler.exe ^< input.tc ^> output.s
echo   toyc_compiler.exe -opt ^< input.tc ^> output.s
echo.
echo 环境要求:
echo   - MinGW-w64/MSYS2 UCRT64环境
echo   - g++ (支持C++20)
echo   - CMake (可选，推荐)
goto :eof
