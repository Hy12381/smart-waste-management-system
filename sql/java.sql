/*
 Navicat Premium Data Transfer

 Source Server         : localhost_3306
 Source Server Type    : MySQL
 Source Server Version : 80012
 Source Host           : localhost:3306
 Source Schema         : java

 Target Server Type    : MySQL
 Target Server Version : 80012
 File Encoding         : 65001

 Date: 10/01/2025 19:02:26
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for point_history
-- ----------------------------
DROP TABLE IF EXISTS `point_history`;
CREATE TABLE `point_history`  (
  `history_id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `points` int(11) NOT NULL,
  `action` varchar(100) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL,
  `waste_id` int(11) NULL DEFAULT NULL,
  `create_time` timestamp(0) NULL DEFAULT CURRENT_TIMESTAMP(0),
  PRIMARY KEY (`history_id`) USING BTREE,
  INDEX `user_id`(`user_id`) USING BTREE,
  INDEX `waste_id`(`waste_id`) USING BTREE
) ENGINE = MyISAM AUTO_INCREMENT = 18 CHARACTER SET = utf8 COLLATE = utf8_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of point_history
-- ----------------------------
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- Point history seed data removed for public repository.
-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `user_id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL,
  `password` varchar(255) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL,
  `role` varchar(20) CHARACTER SET utf8 COLLATE utf8_unicode_ci NULL DEFAULT 'user',
  `points` int(11) NULL DEFAULT 0,
  `create_time` datetime(0) NULL DEFAULT CURRENT_TIMESTAMP(0),
  PRIMARY KEY (`user_id`) USING BTREE,
  UNIQUE INDEX `username`(`username`) USING BTREE
) ENGINE = MyISAM AUTO_INCREMENT = 7 CHARACTER SET = utf8 COLLATE = utf8_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of users
-- ----------------------------
-- User seed data removed for public repository.
-- User seed data removed for public repository.
-- User seed data removed for public repository.
-- ----------------------------
-- Table structure for waste_items
-- ----------------------------
DROP TABLE IF EXISTS `waste_items`;
CREATE TABLE `waste_items`  (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL,
  `category` varchar(50) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8 COLLATE utf8_unicode_ci NULL,
  `image_url` varchar(255) CHARACTER SET utf8 COLLATE utf8_unicode_ci NULL DEFAULT NULL,
  `user_id` int(11) NOT NULL,
  `create_time` datetime(0) NOT NULL,
  `status` varchar(20) CHARACTER SET utf8 COLLATE utf8_unicode_ci NULL DEFAULT 'pending',
  `points` int(11) NULL DEFAULT 0 COMMENT '积分',
  `reject_reason` text CHARACTER SET utf8 COLLATE utf8_unicode_ci NULL COMMENT '拒绝原因',
  `audit_time` timestamp(0) NULL DEFAULT NULL COMMENT '审核时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `user_id`(`user_id`) USING BTREE
) ENGINE = MyISAM AUTO_INCREMENT = 58 CHARACTER SET = utf8 COLLATE = utf8_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of waste_items
-- ----------------------------
INSERT INTO `waste_items` VALUES (56, '废弃玻璃瓶', '可回收物', '虽然玻璃可以回收，但不当处理或随意丢弃的玻璃瓶会在自然环境中长期存在，影响生态平衡。', 'images/recyclable/97f252ea-c3fb-489c-8a85-26d94e9ec585.jpg', 1, '2025-01-09 14:02:31', 'pending', 0, NULL, NULL);
INSERT INTO `waste_items` VALUES (38, '油漆', '有害垃圾', '油漆中的有机溶剂如苯、甲苯、二甲苯等对呼吸道有刺激作用，可能引起咳嗽、喉咙痛、胸闷等症状，长期接触高浓度油漆可能导致慢性阻塞性肺疾病、肺纤维化等严重呼吸道疾病', 'images/hazardous/4a23430d-a6a9-400f-a410-f0b60c8185b1.jpg', 5, '2024-12-27 12:39:31', 'approved', 15, NULL, '2024-12-27 12:40:43');
INSERT INTO `waste_items` VALUES (34, '碎陶瓷', '其他垃圾', '瓷碎片由于物理和化学性质稳定，不易分解、腐蚀，长期堆积会对生态环境造成影响。它们占用土地资源，对土壤、水源等生态环境造成污染\r\n。此外，陶瓷碎片中的有害物质如重金属、放射性物质等可能对人体健康产生潜在危害\r\n', 'images/other/a5718bda-6bdd-415b-9dca-b8fd1ca920d6.jpg', 1, '2024-12-27 12:10:06', 'approved', 5, NULL, '2024-12-27 12:26:18');
INSERT INTO `waste_items` VALUES (20, '玻璃瓶', '可回收物', '清洗干净后投放，避免破碎，可重复利用', 'images/recyclable/df91428b-ae25-47fd-8e92-f82e5e002a39.jpg', 5, '2024-12-26 16:46:06', 'approved', 10, NULL, '2024-12-26 16:49:31');
INSERT INTO `waste_items` VALUES (22, '水果皮', '厨余垃圾', '易腐烂，及时投放，可制成肥料', 'images/kitchen/5344bd55-f468-4a6a-baf5-1706186412ea.jpg', 5, '2024-12-26 16:48:13', 'approved', 5, NULL, '2024-12-26 16:49:27');
INSERT INTO `waste_items` VALUES (32, '灰尘', '其他垃圾', '长时间接触灰尘可能引发过敏反应、呼吸道问题以及其他健康隐患，特别是在灰尘中存在有害物质或细菌时', 'images/other/c4d6c0fe-74e7-4c50-92b0-e63b5d0086a4.jpg', 5, '2024-12-27 12:07:17', 'approved', 5, NULL, '2024-12-27 12:26:24');
INSERT INTO `waste_items` VALUES (33, '纸巾', '其他垃圾', '用过的纸巾可能含有病原体，如细菌、病毒或真菌，特别是在感冒、流感或其他传染病期间，接触这些纸巾可能增加交叉感染的风险。', 'images/other/6fe5f334-50c3-44fb-a0ec-30e9e5209cf2.jpg', 5, '2024-12-27 12:08:12', 'approved', 5, NULL, '2024-12-27 12:26:22');
INSERT INTO `waste_items` VALUES (35, '保鲜膜', '其他垃圾', '保鲜膜难以降解，如果不当处理，会对土壤和水源造成污染，影响生态环境\r\n', 'images/other/45d1cd8a-6b4e-40d0-9532-e884815d1f2e.jpg', 1, '2024-12-27 12:14:56', 'approved', 5, NULL, '2024-12-27 12:23:56');
INSERT INTO `waste_items` VALUES (36, '电池', '有害垃圾', '电池中的化学物质可能对自然环境造成严重污染。一旦电池处理不当，其内含的重金属和有害物质会泄漏到土壤和地下水源中，对环境造成长期累积的影响', 'images/hazardous/94ccae28-e1b7-407b-85e4-cc99c8809c6c.jpg', 1, '2024-12-27 12:25:09', 'approved', 15, NULL, '2024-12-27 12:25:34');
INSERT INTO `waste_items` VALUES (37, '灯管', '有害垃圾', '管中含有重金属如汞、铅、镉等，这些物质对人体和环境都有一定的危害性\r\n。汞本身毒性很强，对人体的中枢神经破坏力十分大\r\n', 'images/hazardous/18983cf4-cd7b-4a95-8d13-b16c5e71d9d1.jpg', 5, '2024-12-27 12:34:54', 'approved', 15, NULL, '2024-12-27 12:35:53');
INSERT INTO `waste_items` VALUES (40, '腐烂的水果', '厨余垃圾', '腐烂的水果中可能含有大量的细菌和霉菌，如扩展青霉等，这些微生物会对人体消化系统和免疫系统产生负面影响', 'images/kitchen/e62d488d-8700-40da-8eef-6d4c4b0aab1b.jpg', 1, '2024-12-27 12:49:41', 'approved', 5, NULL, '2024-12-27 12:49:44');
INSERT INTO `waste_items` VALUES (41, '泡过的茶叶', '厨余垃圾', '茶叶泡过后如果长时间放置，可能会受到周围环境的污染，茶水中的微生物数量增多，存在健康隐患，如可能导致腹泻等\r\n', 'images/kitchen/5b0e6ef3-fbc1-4c1b-a0d5-c0ad1f846921.jpg', 1, '2024-12-27 12:52:59', 'approved', 5, NULL, '2024-12-27 12:53:03');
INSERT INTO `waste_items` VALUES (42, '坏掉的蔬菜', '厨余垃圾', '腐烂蔬菜中的硝酸盐在硝酸盐还原菌的作用下可形成亚硝酸盐，从而导致腐烂蔬菜中的亚硝酸盐含量增加，可能造成亚硝酸盐中毒。亚硝酸盐进入人体后，可使血液失去携带氧气的功能，造成人体缺氧，引起头痛、头晕、恶心、呕吐等症状', 'images/kitchen/0e319cc8-8276-4be9-85fb-39cce975475a.jpg', 1, '2024-12-27 12:58:04', 'approved', 5, NULL, '2024-12-27 12:58:09');
INSERT INTO `waste_items` VALUES (55, '塑料瓶', '可回收物', '塑料瓶在自然环境中无法降解，可能需要上百年才能完全分解。这导致水体、土壤和空气的污染，对生态系统造成长期影响', 'images/recyclable/a94dc903-d18d-4659-bec2-0878d63df8d9.jpg', 1, '2025-01-09 14:02:04', 'pending', 0, NULL, NULL);
INSERT INTO `waste_items` VALUES (44, '废纸', '可回收物', '利用废纸生产纸和纸板可以节省大量用于制造纸浆的木材及其它造纸纤维原料。', 'images/recyclable/ed60958d-f48a-45d1-9270-876aeb6f6655.jpg', 6, '2024-12-27 13:09:04', 'approved', 10, NULL, '2024-12-27 13:09:22');

SET FOREIGN_KEY_CHECKS = 1;
