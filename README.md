# 智能垃圾分类管理系统

基于 Jakarta EE 的垃圾分类与积分管理 Web 系统，提供垃圾信息上传、审核、分类指南、数据统计和用户积分记录等功能。

## 核心功能

- 用户注册、登录与访问权限控制
- 垃圾条目上传、编辑、删除和审核
- 可回收物、厨余垃圾、有害垃圾及其他垃圾分类指南
- 图片处理与垃圾信息展示
- 用户积分更新和积分历史查询
- 分类数据统计与可视化页面

## 技术栈

- Java 21
- Jakarta EE 10、Servlet、JSP、JSTL
- Maven / WAR
- MySQL 8、JDBC
- OpenCV、Thumbnailator、Gson
- HTML、CSS、JavaScript

## 环境准备

- JDK 21
- Maven 3.9+
- MySQL 8
- 支持 Jakarta EE 的 Web 容器（如 Tomcat 10.1+）

## 数据库初始化

```bash
mysql -u root -p -e "CREATE DATABASE java CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -u root -p java < sql/java.sql
```

公开版本已经移除原始用户和积分历史记录。

设置数据库环境变量：

```powershell
$env:DB_URL='jdbc:mysql://localhost:3306/java?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai'
$env:DB_USER='root'
$env:DB_PASSWORD='your-password'
```

## 构建与部署

```bash
mvn clean package
```

将生成的 `target/smart-waste-management-1.0-SNAPSHOT.war` 部署到 Tomcat，然后访问对应应用路径。

## 项目结构

```text
src/main/java/com/hhy/
├── dao/       数据访问
├── filter/    登录鉴权
├── model/     领域模型
├── service/   积分业务
├── servlet/   页面与接口控制器
└── util/      数据库连接
web/           JSP 页面与静态资源
sql/           脱敏后的数据库结构和演示数据
```

## 安全说明

数据库地址、用户名和密码均从环境变量读取；公开仓库不包含原始用户数据、积分历史或本地构建产物。
