<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>上传垃圾图片 - 智能垃圾分类系统</title>
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        body {
            background-color: #f8f9fa;
        }
        .upload-header {
            background: linear-gradient(135deg, #0d6efd 0%, #0dcaf0 100%);
            padding: 40px 0;
            margin-bottom: 30px;
            color: white;
            border-radius: 0 0 15px 15px;
        }
        .upload-container {
            background: white;
            border-radius: 15px;
            padding: 30px;
            margin-bottom: 30px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }
        .upload-area {
            border: 2px dashed #dee2e6;
            border-radius: 15px;
            padding: 40px;
            text-align: center;
            transition: all 0.3s ease;
            cursor: pointer;
            margin-bottom: 20px;
        }
        .upload-area:hover {
            border-color: #0d6efd;
            background-color: rgba(13, 110, 253, 0.05);
        }
        .upload-area.dragover {
            border-color: #0d6efd;
            background-color: rgba(13, 110, 253, 0.1);
        }
        .upload-icon {
            font-size: 3rem;
            color: #0d6efd;
            margin-bottom: 15px;
        }
        .preview-image {
            max-width: 100%;
            max-height: 300px;
            border-radius: 10px;
            margin-top: 20px;
        }
        .form-floating {
            margin-bottom: 15px;
        }
        .form-control {
            border-radius: 10px;
            padding: 12px;
            border: 2px solid #e9ecef;
        }
        .form-control:focus {
            border-color: #0d6efd;
            box-shadow: 0 0 0 0.25rem rgba(13, 110, 253, 0.1);
        }
        .btn-upload {
            border-radius: 10px;
            padding: 12px 30px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: all 0.3s ease;
            background: linear-gradient(135deg, #0d6efd 0%, #0dcaf0 100%);
            border: none;
        }
        .btn-upload:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(13, 110, 253, 0.2);
        }
        .category-select {
            margin-bottom: 20px;
        }
        .category-option {
            border: 2px solid #e9ecef;
            border-radius: 10px;
            padding: 15px;
            margin-bottom: 10px;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
        }
        .category-option:hover {
            border-color: #0d6efd;
            background-color: rgba(13, 110, 253, 0.05);
        }
        .category-option.selected {
            border-color: #0d6efd;
            background-color: rgba(13, 110, 253, 0.1);
        }
        .category-option i {
            font-size: 1.5rem;
            margin-right: 15px;
            color: #0d6efd;
        }
        .category-option .category-info {
            flex: 1;
        }
        .category-option .category-name {
            font-weight: 600;
            margin-bottom: 5px;
        }
        .category-option .category-desc {
            font-size: 0.875rem;
            color: #6c757d;
        }
        .hidden {
            display: none;
        }
    </style>
</head>
<body>
    <jsp:include page="/WEB-INF/includes/navbar.jsp"/>
    
    <%
        // 检查用户是否已登录
        String username = (String) session.getAttribute("username");
        if (username == null) {
            response.sendRedirect("login.jsp");
            return;
        }
    %>
    
    <div class="container">
        <div class="upload-header text-center">
            <h1><i class="bi bi-upload"></i> 上传垃圾图片</h1>
            <p class="lead">上传图片进行智能识别分类，获取积分奖励</p>
        </div>
        
        <div class="upload-container">
            <form action="waste-upload" method="post" enctype="multipart/form-data" id="uploadForm">
                <div class="upload-area" id="dropZone" onclick="document.getElementById('imageInput').click();">
                    <i class="bi bi-cloud-upload upload-icon"></i>
                    <h4>点击或拖拽图片到此处上传</h4>
                    <p class="text-muted">支持 JPG、PNG 格式，最大 10MB</p>
                    <input type="file" id="imageInput" name="image" accept="image/*" class="hidden" required>
                    <img id="preview" class="preview-image" style="display: none;">
                </div>
                
                <div class="form-floating mb-3">
                    <input type="text" class="form-control" id="name" name="name" placeholder="垃圾名称" required>
                    <label for="name">垃圾名称</label>
                </div>
                
                <div class="form-floating mb-3">
                    <textarea class="form-control" id="description" name="description" style="height: 100px" 
                              placeholder="描述信息"></textarea>
                    <label for="description">描述信息（选填）</label>
                </div>

                <div class="category-select">
                    <h5 class="mb-3">选择垃圾类别</h5>
                    <input type="hidden" name="category" id="categoryInput" required>
                    
                    <div class="category-option" data-category="可回收物">
                        <i class="bi bi-recycle"></i>
                        <div class="category-info">
                            <div class="category-name">可回收物</div>
                            <div class="category-desc">适宜回收利用和资源化利用的生活废弃物</div>
                        </div>
                    </div>
                    
                    <div class="category-option" data-category="有害垃圾">
                        <i class="bi bi-exclamation-triangle"></i>
                        <div class="category-info">
                            <div class="category-name">有害垃圾</div>
                            <div class="category-desc">对人体健康或自然环境造成直接或潜在危害的废弃物</div>
                        </div>
                    </div>
                    
                    <div class="category-option" data-category="厨余垃圾">
                        <i class="bi bi-egg-fried"></i>
                        <div class="category-info">
                            <div class="category-name">厨余垃圾</div>
                            <div class="category-desc">日常生活中产生的容易腐烂的生物质废弃物</div>
                        </div>
                    </div>
                    
                    <div class="category-option" data-category="其他垃圾">
                        <i class="bi bi-trash"></i>
                        <div class="category-info">
                            <div class="category-name">其他垃圾</div>
                            <div class="category-desc">除可回收物、有害垃圾、厨余垃圾以外的其他生活废弃物</div>
                        </div>
                    </div>
                </div>
                
                <button type="submit" class="btn btn-upload w-100">
                    <i class="bi bi-upload"></i> 上传图片
                </button>
            </form>
        </div>
    </div>

    <script src="js/bootstrap.bundle.min.js"></script>
    <script>
        // 文件拖拽上传
        const dropZone = document.getElementById('dropZone');
        const imageInput = document.getElementById('imageInput');
        const preview = document.getElementById('preview');
        const uploadForm = document.getElementById('uploadForm');
        const categoryInput = document.getElementById('categoryInput');

        // 拖拽事件处理
        dropZone.addEventListener('dragover', (e) => {
            e.preventDefault();
            dropZone.classList.add('dragover');
        });

        dropZone.addEventListener('dragleave', () => {
            dropZone.classList.remove('dragover');
        });

        dropZone.addEventListener('drop', (e) => {
            e.preventDefault();
            dropZone.classList.remove('dragover');
            
            const files = e.dataTransfer.files;
            if (files.length > 0) {
                imageInput.files = files;
                showPreview(files[0]);
                // 在提交前确保文件输入可见
                imageInput.classList.remove('hidden');
            }
        });

        // 文件选择处理
        imageInput.addEventListener('change', (e) => {
            const file = e.target.files[0];
            if (file) {
                showPreview(file);
                // 在提交前确保文件输入可见
                imageInput.classList.remove('hidden');
            }
        });

        // 显示图片预览
        function showPreview(file) {
            if (file && file.type.startsWith('image/')) {
                const reader = new FileReader();
                reader.onload = (e) => {
                    preview.src = e.target.result;
                    preview.style.display = 'block';
                };
                reader.readAsDataURL(file);
            }
        }

        // 分类选择处理
        document.querySelectorAll('.category-option').forEach(option => {
            option.addEventListener('click', function() {
                // 移除其他选项的选中状态
                document.querySelectorAll('.category-option').forEach(opt => {
                    opt.classList.remove('selected');
                });
                // 添加当前选项的选中状态
                this.classList.add('selected');
                // 设置隐藏输入框的值
                categoryInput.value = this.dataset.category;
            });
        });

        // 表单提交处理
        uploadForm.addEventListener('submit', async (e) => {
            e.preventDefault();
            
            // 检查是否选择了分类
            if (!categoryInput.value) {
                alert('请选择垃圾类别');
                return;
            }
            
            const formData = new FormData(uploadForm);
            
            try {
                const response = await fetch('waste-upload', {
                    method: 'POST',
                    body: formData
                });
                
                const result = await response.json();
                if (response.ok && result.success) {
                    window.location.href = 'waste-list.jsp';
                } else {
                    alert(result.message || '上传失败，请重试');
                }
            } catch (error) {
                console.error('Error:', error);
                alert('上传失败，请重试');
            }
        });
    </script>
</body>
</html>
