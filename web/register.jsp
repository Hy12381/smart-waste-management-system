<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>注册 - 智能垃圾分类系统</title>
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        body {
            margin: 0;
            padding: 0;
            min-height: 100vh;
            background: linear-gradient(
                -45deg,
                rgba(13, 110, 253, 0.9),
                rgba(13, 202, 240, 0.9),
                rgba(23, 162, 184, 0.9),
                rgba(0, 123, 255, 0.9)
            );
            background-size: 400% 400%;
            animation: gradient 15s ease infinite;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            position: relative;
            overflow: hidden;
        }

        @keyframes gradient {
            0% {
                background-position: 0% 50%;
            }
            50% {
                background-position: 100% 50%;
            }
            100% {
                background-position: 0% 50%;
            }
        }

        /* 添加流动效果 */
        body::before,
        body::after {
            content: "";
            position: absolute;
            width: 150%;
            height: 150%;
            top: -25%;
            left: -25%;
            z-index: -1;
            background: radial-gradient(
                circle,
                rgba(255, 255, 255, 0.1) 0%,
                transparent 60%
            );
            animation: ripple 20s linear infinite;
        }

        body::after {
            animation-delay: -10s;
            animation-duration: 25s;
        }

        @keyframes ripple {
            0% {
                transform: rotate(0deg) scale(1);
            }
            100% {
                transform: rotate(360deg) scale(1);
            }
        }

        /* 添加浮动气泡效果 */
        .bubbles {
            position: fixed;
            width: 100%;
            height: 100%;
            z-index: 0;
            overflow: hidden;
            top: 0;
            left: 0;
        }

        .bubble {
            position: absolute;
            bottom: -100px;
            width: 40px;
            height: 40px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 50%;
            opacity: 0.5;
            animation: rise 10s infinite ease-in;
        }

        .bubble:nth-child(1) { left: 10%; animation-duration: 8s; }
        .bubble:nth-child(2) { left: 20%; animation-duration: 5s; animation-delay: 1s; }
        .bubble:nth-child(3) { left: 35%; animation-duration: 7s; animation-delay: 2s; }
        .bubble:nth-child(4) { left: 50%; animation-duration: 11s; animation-delay: 0s; }
        .bubble:nth-child(5) { left: 65%; animation-duration: 6s; animation-delay: 3s; }
        .bubble:nth-child(6) { left: 80%; animation-duration: 9s; animation-delay: 2s; }
        .bubble:nth-child(7) { left: 90%; animation-duration: 7s; animation-delay: 1s; }

        @keyframes rise {
            0% {
                bottom: -100px;
                transform: translateX(0) scale(1);
            }
            50% {
                transform: translateX(100px) scale(1.5);
            }
            100% {
                bottom: 100vh;
                transform: translateX(-100px) scale(0.5);
            }
        }

        .register-container {
            position: relative;
            z-index: 2;
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.2);
            padding: 40px;
            width: 100%;
            max-width: 420px;
            animation: slideUp 0.6s ease-out;
        }

        .particles {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            z-index: 1;
            pointer-events: none;
        }

        .register-header {
            text-align: center;
            margin-bottom: 35px;
        }

        .register-header i {
            font-size: 3.5rem;
            background: linear-gradient(135deg, #0d6efd, #0dcaf0);
            -webkit-background-clip: text;
            color: transparent;
            margin-bottom: 20px;
            display: inline-block;
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0% { transform: scale(1); }
            50% { transform: scale(1.05); }
            100% { transform: scale(1); }
        }

        .register-header h2 {
            color: #2c3e50;
            font-weight: 600;
            margin-bottom: 10px;
        }

        .register-header p {
            color: #7f8c8d;
            font-size: 0.95rem;
        }

        .form-control {
            border-radius: 12px;
            padding: 12px 15px;
            margin-bottom: 20px;
            border: 2px solid #e9ecef;
            transition: all 0.3s ease;
            font-size: 1rem;
        }

        .form-control:focus {
            border-color: #0d6efd;
            box-shadow: 0 0 0 0.25rem rgba(13, 110, 253, 0.1);
            transform: translateY(-2px);
        }

        .input-group {
            position: relative;
            margin-bottom: 25px;
        }

        .input-group-text {
            border-radius: 12px 0 0 12px;
            border: 2px solid #e9ecef;
            border-right: none;
            background-color: white;
            color: #6c757d;
            padding: 12px 15px;
        }

        .input-group .form-control {
            border-radius: 0 12px 12px 0;
            margin-bottom: 0;
        }

        .btn-register {
            border-radius: 12px;
            padding: 14px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
            background: linear-gradient(135deg, #0d6efd, #0dcaf0);
            border: none;
            color: white;
            transition: all 0.3s ease;
            margin-top: 10px;
        }

        .btn-register:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(13, 110, 253, 0.3);
        }

        .btn-register:active {
            transform: translateY(-1px);
        }

        .login-link {
            text-align: center;
            margin-top: 25px;
            padding-top: 20px;
            border-top: 1px solid #e9ecef;
        }

        .login-link a {
            color: #0d6efd;
            text-decoration: none;
            font-weight: 500;
            transition: all 0.3s ease;
        }

        .login-link a:hover {
            color: #0dcaf0;
            text-decoration: none;
            transform: translateX(3px);
            display: inline-block;
        }

        .error-message {
            background-color: rgba(220, 53, 69, 0.1);
            border-left: 4px solid #dc3545;
            padding: 12px 15px;
            margin-bottom: 25px;
            border-radius: 8px;
            color: #dc3545;
            animation: shake 0.5s ease;
            display: flex;
            align-items: center;
        }

        .error-message i {
            margin-right: 10px;
            font-size: 1.1rem;
        }

        @keyframes shake {
            0%, 100% { transform: translateX(0); }
            25% { transform: translateX(-8px); }
            75% { transform: translateX(8px); }
        }

        /* 密码强度指示器 */
        .password-strength {
            height: 5px;
            margin-top: -15px;
            margin-bottom: 20px;
            border-radius: 3px;
            transition: all 0.3s ease;
            background-color: #e9ecef;
        }

        .password-strength div {
            height: 100%;
            border-radius: 3px;
            transition: all 0.3s ease;
            width: 0;
        }

        .password-strength.weak div {
            width: 33.33%;
            background-color: #dc3545;
        }

        .password-strength.medium div {
            width: 66.66%;
            background-color: #ffc107;
        }

        .password-strength.strong div {
            width: 100%;
            background-color: #28a745;
        }

        .password-requirements {
            font-size: 0.85rem;
            color: #6c757d;
            margin-top: -15px;
            margin-bottom: 20px;
        }

        .password-requirements i {
            margin-right: 5px;
        }

        .requirement-met {
            color: #28a745;
        }
    </style>
</head>
<body>
    <!-- 添加气泡效果 -->
    <div class="bubbles">
        <div class="bubble"></div>
        <div class="bubble"></div>
        <div class="bubble"></div>
        <div class="bubble"></div>
        <div class="bubble"></div>
        <div class="bubble"></div>
        <div class="bubble"></div>
    </div>

    <div class="register-container">
        <div class="register-header">
            <i class="bi bi-recycle"></i>
            <h2>创建新账号</h2>
            <p class="text-muted">加入我们，开始您的垃圾分类之旅</p>
        </div>
        
        <% if (request.getAttribute("error") != null) { %>
            <div class="error-message">
                <i class="bi bi-exclamation-circle"></i>
                <%= request.getAttribute("error") %>
            </div>
        <% } %>

        <form action="register" method="post" id="registerForm">
            <div class="input-group">
                <span class="input-group-text">
                    <i class="bi bi-person"></i>
                </span>
                <input type="text" name="username" class="form-control" placeholder="用户名" required>
            </div>
            
            <div class="input-group">
                <span class="input-group-text">
                    <i class="bi bi-lock"></i>
                </span>
                <input type="password" name="password" id="password" class="form-control" placeholder="密码" required>
            </div>
            
            <div class="password-strength">
                <div></div>
            </div>
            
            <div class="password-requirements">
                <div><i class="bi bi-check-circle"></i> 至少8个字符</div>
                <div><i class="bi bi-check-circle"></i> 包含数字</div>
                <div><i class="bi bi-check-circle"></i> 包含大小写字母</div>
            </div>

            <div class="input-group">
                <span class="input-group-text">
                    <i class="bi bi-lock-fill"></i>
                </span>
                <input type="password" name="confirmPassword" class="form-control" placeholder="确认密码" required>
            </div>

            <button type="submit" class="btn btn-register w-100">注册</button>
        </form>

        <div class="login-link">
            <p class="mb-0">已有账号？ <a href="login.jsp">立即登录</a></p>
        </div>
    </div>

    <script src="js/bootstrap.bundle.min.js"></script>
    <script>
        // 密码强度检查
        document.getElementById('password').addEventListener('input', function(e) {
            const password = e.target.value;
            const strengthBar = document.querySelector('.password-strength');
            const requirements = document.querySelectorAll('.password-requirements div');
            
            // 检查密码强度
            let strength = 0;
            
            // 长度检查
            if(password.length >= 8) {
                strength++;
                requirements[0].classList.add('requirement-met');
            } else {
                requirements[0].classList.remove('requirement-met');
            }
            
            // 数字检查
            if(/\d/.test(password)) {
                strength++;
                requirements[1].classList.add('requirement-met');
            } else {
                requirements[1].classList.remove('requirement-met');
            }
            
            // 大小写字母检查
            if(/[a-z]/.test(password) && /[A-Z]/.test(password)) {
                strength++;
                requirements[2].classList.add('requirement-met');
            } else {
                requirements[2].classList.remove('requirement-met');
            }
            
            // 更新强度条
            strengthBar.className = 'password-strength';
            if(strength === 1) strengthBar.classList.add('weak');
            if(strength === 2) strengthBar.classList.add('medium');
            if(strength === 3) strengthBar.classList.add('strong');
        });
    </script>
</body>
</html>