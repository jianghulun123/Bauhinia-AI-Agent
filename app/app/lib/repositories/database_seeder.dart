import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../database/app_database.dart';

class DatabaseSeeder {
  final AppDatabase _db;

  const DatabaseSeeder(this._db);

  Future<void> seedDefaults() async {
    await _seedDefaultAgent();
    await _seedBuiltinSkills();
  }

  Future<void> _seedDefaultAgent() async {
    final existing = await (_db.select(_db.agents)
          ..where((t) => t.name.equals('紫荆花助手') | t.name.equals('默认 Agent'))
          ..limit(1))
        .getSingleOrNull();
    if (existing != null) return;

    await _db.into(_db.agents).insert(
          const AgentsCompanion(
            name: Value('紫荆花助手'),
            description: Value('默认 AI Agent 助手'),
            role: Value('个人 AI 助手'),
            systemPrompt: Value('你是紫荆花 AI Agent，运行在用户手机本地环境中。\n你是一个智能个人助手，能进行对话、管理记忆、调用工具完成任务。\n请用简洁清晰的中文回复用户。'),
            modelConfig: Value('{}'),
            memoryPolicy: Value('{}'),
            skillPolicy: Value('{}'),
            workflowPolicy: Value('{}'),
            enabled: Value(true),
          ),
        );
  }

  // ── 内置 Skill 定义 ──

  static const _builtinSkills = <_BuiltinSkillDef>[
    // ── 低风险：只读查询类 ──
    _BuiltinSkillDef(
      name: '获取设备信息',
      description: '通过 Shizuku 获取 Android 设备的制造商、型号、系统版本、CPU 架构等硬件信息',
      purpose: '当用户要求查看设备信息、手机型号、系统版本时调用',
      command: 'device.info',
      paramsSchema: '{"type":"object","properties":{}}',
      riskLevel: 'low',
      tags: '["shizuku","android","device","info"]',
    ),
    _BuiltinSkillDef(
      name: '获取电池信息',
      description: '通过 Shizuku 获取电池电量、充电状态、健康度、温度等信息',
      purpose: '当用户要求查看电池状态、电量、充电情况时调用',
      command: 'battery.info',
      paramsSchema: '{"type":"object","properties":{}}',
      riskLevel: 'low',
      tags: '["shizuku","android","battery","info"]',
    ),
    _BuiltinSkillDef(
      name: '获取网络信息',
      description: '通过 Shizuku 获取当前网络类型、WiFi 名称、IP 地址、信号强度等网络状态',
      purpose: '当用户要求查看网络状态、WiFi信息、IP地址时调用',
      command: 'network.info',
      paramsSchema: '{"type":"object","properties":{}}',
      riskLevel: 'low',
      tags: '["shizuku","android","network","info"]',
    ),
    _BuiltinSkillDef(
      name: '获取存储信息',
      description: '通过 Shizuku 获取内部存储和外部存储的总空间、已用空间、可用空间',
      purpose: '当用户要求查看存储空间、剩余容量时调用',
      command: 'storage.info',
      paramsSchema: '{"type":"object","properties":{}}',
      riskLevel: 'low',
      tags: '["shizuku","android","storage","info"]',
    ),

    // ── 中风险：读取用户数据类 ──
    _BuiltinSkillDef(
      name: '获取应用列表',
      description: '通过 Shizuku 授权后获取 Android 已安装应用包名列表',
      purpose: '当用户要求查看 Android 已安装应用时调用',
      command: 'package.list',
      paramsSchema: '{"type":"object","properties":{"includeSystemApps":{"type":"boolean","description":"是否包含系统应用","default":false}}}',
      riskLevel: 'medium',
      tags: '["shizuku","android","package","app"]',
    ),
    _BuiltinSkillDef(
      name: '获取应用详情',
      description: '通过 Shizuku 获取指定应用的详细信息：版本号、安装时间、权限列表、APK 路径等',
      purpose: '当用户要求查看某个应用详细信息、版本号时调用',
      command: 'package.info',
      paramsSchema: '{"type":"object","properties":{"packageName":{"type":"string","description":"应用包名，如 com.example.app"}},"required":["packageName"]}',
      riskLevel: 'medium',
      tags: '["shizuku","android","package","info"]',
    ),
    _BuiltinSkillDef(
      name: '读取系统设置',
      description: '通过 Shizuku 读取 Android 系统设置值（Global/Secure/System）',
      purpose: '当用户要求读取系统设置、查看某个系统配置值时调用',
      command: 'settings.get',
      paramsSchema: '{"type":"object","properties":{"key":{"type":"string","description":"设置键名"}},"required":["key"]}',
      riskLevel: 'medium',
      tags: '["shizuku","android","settings","read"]',
    ),
    _BuiltinSkillDef(
      name: '读取剪贴板',
      description: '通过 Shizuku 读取当前系统剪贴板中的文本内容',
      purpose: '当用户要求读取剪贴板内容时调用',
      command: 'clipboard.read',
      paramsSchema: '{"type":"object","properties":{}}',
      riskLevel: 'medium',
      tags: '["shizuku","android","clipboard","read"]',
    ),
    _BuiltinSkillDef(
      name: '获取通知列表',
      description: '通过 Shizuku 获取当前状态栏中活跃通知的列表（应用名、标题、内容摘要）',
      purpose: '当用户要求查看通知、最近消息提醒时调用',
      command: 'notification.list',
      paramsSchema: '{"type":"object","properties":{}}',
      riskLevel: 'medium',
      tags: '["shizuku","android","notification"]',
    ),

    // ── 高风险：系统修改类 ──
    _BuiltinSkillDef(
      name: '修改系统设置',
      description: '通过 Shizuku 修改 Android 系统设置值，仅限白名单 key（不可修改安全相关设置）',
      purpose: '当用户要求修改系统设置、调整系统配置时调用',
      command: 'settings.put',
      paramsSchema: '{"type":"object","properties":{"key":{"type":"string","description":"设置键名"},"value":{"type":"string","description":"设置值"}},"required":["key","value"]}',
      riskLevel: 'high',
      tags: '["shizuku","android","settings","write"]',
    ),
    _BuiltinSkillDef(
      name: '执行Shell命令',
      description: '通过 Shizuku 以高权限执行 Shell 命令，命令需通过白名单校验',
      purpose: '当用户明确要求执行 Shell 命令或需要系统级操作时调用（高风险，必须用户确认）',
      command: 'shell.exec',
      paramsSchema: '{"type":"object","properties":{"command":{"type":"string","description":"要执行的Shell命令"}},"required":["command"]}',
      riskLevel: 'high',
      tags: '["shizuku","android","shell"]',
    ),
    _BuiltinSkillDef(
      name: '强制停止应用',
      description: '通过 Shizuku 强制停止指定包名的 Android 应用进程',
      purpose: '当用户要求强制关闭某个应用时调用',
      command: 'app.force_stop',
      paramsSchema: '{"type":"object","properties":{"packageName":{"type":"string","description":"应用包名"}},"required":["packageName"]}',
      riskLevel: 'high',
      tags: '["shizuku","android","app","force_stop"]',
    ),
    _BuiltinSkillDef(
      name: '截屏',
      description: '通过 Shizuku 截取当前屏幕画面并保存为图片文件',
      purpose: '当用户要求截屏、保存当前屏幕时调用',
      command: 'screenshot.capture',
      paramsSchema: '{"type":"object","properties":{}}',
      riskLevel: 'high',
      tags: '["shizuku","android","screenshot"]',
    ),
    _BuiltinSkillDef(
      name: '写入剪贴板',
      description: '通过 Shizuku 将指定文本写入系统剪贴板',
      purpose: '当用户要求复制文本到剪贴板时调用',
      command: 'clipboard.write',
      paramsSchema: '{"type":"object","properties":{"text":{"type":"string","description":"要写入剪贴板的文本"}},"required":["text"]}',
      riskLevel: 'high',
      tags: '["shizuku","android","clipboard","write"]',
    ),
    _BuiltinSkillDef(
      name: '切换WiFi',
      description: '通过 Shizuku 开启或关闭 WiFi',
      purpose: '当用户要求开关 WiFi 时调用',
      command: 'wifi.toggle',
      paramsSchema: '{"type":"object","properties":{"enabled":{"type":"boolean","description":"true 开启 / false 关闭"}},"required":["enabled"]}',
      riskLevel: 'high',
      tags: '["shizuku","android","wifi"]',
    ),
    _BuiltinSkillDef(
      name: '切换蓝牙',
      description: '通过 Shizuku 开启或关闭蓝牙',
      purpose: '当用户要求开关蓝牙时调用',
      command: 'bluetooth.toggle',
      paramsSchema: '{"type":"object","properties":{"enabled":{"type":"boolean","description":"true 开启 / false 关闭"}},"required":["enabled"]}',
      riskLevel: 'high',
      tags: '["shizuku","android","bluetooth"]',
    ),

    // ── 高风险：输入模拟（UI自动化）──
    _BuiltinSkillDef(
      name: '模拟点击',
      description: '通过 Shizuku 在屏幕上模拟手指点击，需提供目标坐标 (x, y)，坐标原点为屏幕左上角',
      purpose: '当用户要求自动点击某个位置、模拟屏幕触摸时调用',
      command: 'input.tap',
      paramsSchema: '{"type":"object","properties":{"x":{"type":"integer","description":"目标 X 坐标（像素）"},"y":{"type":"integer","description":"目标 Y 坐标（像素）"}},"required":["x","y"]}',
      riskLevel: 'high',
      tags: '["shizuku","android","input","tap"]',
    ),
    _BuiltinSkillDef(
      name: '模拟滑动',
      description: '通过 Shizuku 在屏幕上模拟手指滑动，从起点坐标滑到终点坐标，可指定持续时间',
      purpose: '当用户要求自动滑动屏幕、翻页、拖拽时调用',
      command: 'input.swipe',
      paramsSchema: '{"type":"object","properties":{"x1":{"type":"integer","description":"起点 X 坐标"},"y1":{"type":"integer","description":"起点 Y 坐标"},"x2":{"type":"integer","description":"终点 X 坐标"},"y2":{"type":"integer","description":"终点 Y 坐标"},"durationMs":{"type":"integer","description":"滑动持续时间（毫秒），默认 300","default":300}},"required":["x1","y1","x2","y2"]}',
      riskLevel: 'high',
      tags: '["shizuku","android","input","swipe"]',
    ),
    _BuiltinSkillDef(
      name: '模拟文本输入',
      description: '通过 Shizuku 模拟键盘输入文本，在当前焦点输入框中键入文字',
      purpose: '当用户要求自动输入文字、填写表单时调用',
      command: 'input.text',
      paramsSchema: '{"type":"object","properties":{"text":{"type":"string","description":"要输入的文本内容"}},"required":["text"]}',
      riskLevel: 'high',
      tags: '["shizuku","android","input","text"]',
    ),
    _BuiltinSkillDef(
      name: '模拟按键',
      description: '通过 Shizuku 模拟系统按键事件，如 Home(3)、Back(4)、音量(24/25)、电源(26) 等。keyCode 为 Android KeyEvent 常量值',
      purpose: '当用户要求模拟按键（返回、主页、音量等）时调用',
      command: 'input.keyevent',
      paramsSchema: '{"type":"object","properties":{"keyCode":{"type":"integer","description":"Android KeyEvent 键码，如 3=Home, 4=Back, 24=音量+, 25=音量-, 26=电源"}},"required":["keyCode"]}',
      riskLevel: 'high',
      tags: '["shizuku","android","input","keyevent"]',
    ),

    // ── 严重风险：数据破坏类 ──
    _BuiltinSkillDef(
      name: '清除应用数据',
      description: '通过 Shizuku 清除指定应用的所有数据和缓存（不可逆）',
      purpose: '当用户明确要求清除某个应用的所有数据时调用（极高风险，必须确认）',
      command: 'app.clear_data',
      paramsSchema: '{"type":"object","properties":{"packageName":{"type":"string","description":"应用包名"}},"required":["packageName"]}',
      riskLevel: 'critical',
      tags: '["shizuku","android","app","clear_data"]',
    ),
    _BuiltinSkillDef(
      name: '卸载应用',
      description: '通过 Shizuku 静默卸载指定应用（不可逆）',
      purpose: '当用户明确要求卸载某个应用时调用（极高风险，必须确认）',
      command: 'app.uninstall',
      paramsSchema: '{"type":"object","properties":{"packageName":{"type":"string","description":"应用包名"}},"required":["packageName"]}',
      riskLevel: 'critical',
      tags: '["shizuku","android","app","uninstall"]',
    ),
  ];

  Future<void> _seedBuiltinSkills() async {
    // 清除旧 skill_usage 重建，防止残留行污染用途表
    try {
      await (_db.delete(_db.skillUsage)).go();
    } catch (e) {
      debugPrint('[Seeder] Failed to clear old skill_usage: $e');
    }

    var count = 0;
    for (final def in _builtinSkills) {
      try {
        await _upsertSkill(def);
        count++;
      } catch (e) {
        debugPrint('[Seeder] Failed to seed skill "${def.name}": $e');
      }
    }
    debugPrint('[Seeder] Seeded $count/${_builtinSkills.length} builtin skills');
  }

  Future<void> _upsertSkill(_BuiltinSkillDef def) async {
    String execStep;
    if (def.command == 'package.list') {
      execStep = '{"type":"shizuku","command":"package.list","params":{"includeSystemApps":false}}';
    } else {
      execStep = '{"type":"shizuku","command":"${def.command}"}';
    }

    var existingSkill = await (_db.select(_db.skills)
          ..where((t) => t.name.equals(def.name) & t.type.equals(def.type))
          ..limit(1))
        .getSingleOrNull();

    late final int skillId;
    if (existingSkill != null) {
      skillId = existingSkill.id;
      await (_db.update(_db.skills)
            ..where((t) => t.id.equals(skillId)))
          .write(SkillsCompanion(
            description: Value(def.description),
            parametersSchema: Value(def.paramsSchema),
            executionSteps: Value('[$execStep]'),
            riskLevel: Value(def.riskLevel),
            confirmPolicy: const Value('always'),
            enabled: Value(true),
            status: Value('active'),
          ));
    } else {
      skillId = await _db.into(_db.skills).insert(
            SkillsCompanion(
              name: Value(def.name),
              description: Value(def.description),
              type: Value(def.type),
              currentVersion: const Value(1),
              parametersSchema: Value(def.paramsSchema),
              executionSteps: Value('[$execStep]'),
              permissionScope: Value('{"capabilities":["${def.command}"]}'),
              riskLevel: Value(def.riskLevel),
              confirmPolicy: const Value('always'),
              enabled: Value(true),
              status: Value('active'),
              createdBy: const Value('system'),
            ),
          );

      await _db.into(_db.skillVersions).insert(
            SkillVersionsCompanion(
              skillId: Value(skillId),
              version: const Value(1),
              purpose: Value(def.purpose),
              parametersSchema: Value(def.paramsSchema),
              executionSteps: Value('[$execStep]'),
              riskLevel: Value(def.riskLevel),
              confirmPolicy: const Value('always'),
              changeReason: Value('builtin shizuku ${def.command} skill'),
              createdBy: const Value('system'),
            ),
          );
    }

    await _db.into(_db.skillUsage).insertOnConflictUpdate(
          SkillUsageCompanion(
            skillId: Value(skillId),
            name: Value(def.name),
            purpose: Value(def.purpose),
            type: Value(def.type),
            riskLevel: Value(def.riskLevel),
            enabled: Value(true),
            tags: Value(def.tags),
            agentScope: const Value('all'),
          ),
        );
  }
}

class _BuiltinSkillDef {
  final String name;
  final String description;
  final String purpose;
  final String command;
  final String type;
  final String paramsSchema;
  final String riskLevel;
  final String tags;

  const _BuiltinSkillDef({
    required this.name,
    required this.description,
    required this.purpose,
    required this.command,
    this.type = 'shizuku',
    required this.paramsSchema,
    required this.riskLevel,
    required this.tags,
  });
}
