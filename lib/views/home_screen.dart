import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collaborative_to_do/config/app_routes.dart';
import 'package:collaborative_to_do/config/app_theme.dart';
import 'package:collaborative_to_do/config/util.dart';
import 'package:collaborative_to_do/models/task_model.dart';
import 'package:collaborative_to_do/widgets/custom_button.dart';
import 'package:collaborative_to_do/widgets/custom_snckbar.dart';
import 'package:collaborative_to_do/widgets/custom_textButton.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resize/resize.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/task_tile.dart';
import '../widgets/input_field.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _titleC = TextEditingController();
  final TextEditingController _descC = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthViewModel>();
      final vm = context.read<TaskViewModel>();
      if (auth.user != null) {
        vm.listenToTasks(userId: auth.user!.uid);
      }
    });
  }

  @override
  void dispose() {
    _titleC.dispose();
    _descC.dispose();
    super.dispose();
  }

  Future<void> _createTask() async {
    FocusScope.of(context).unfocus();

    final title = _titleC.text.trim();
    final desc = _descC.text.trim();

    if (title.length < 3 || desc.length < 3) {
      showCustomSnackBar(
        context,
        "Both title and description must be at least 3 characters",
        isError: true,
      );
      return;
    }

    final auth = context.read<AuthViewModel>();
    final vm = context.read<TaskViewModel>();

    try {
      final newTask = await vm.createTask(
        title: title,
        description: desc,
        ownerId: auth.user!.uid,
      );

      setState(() {
        _titleC.clear();
        _descC.clear();
      });

      showCustomSnackBar(context, "Task created successfully!", isError: false);
      debugPrint("Task created with ID: ${newTask.id}");
    } catch (e) {
      showCustomSnackBar(context, "Error creating task: $e", isError: true);
    }
  }

  Future<void> _logout() async {
    final authVm = context.read<AuthViewModel>();
    await authVm.logout();
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskVm = context.watch<TaskViewModel>();
    final authVm = context.watch<AuthViewModel>();

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final isTablet = screenWidth > 600;

    return WillPopScope(
      onWillPop: () async {
        FocusScope.of(context).unfocus();
        return true;
      },
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Scaffold(
          backgroundColor: AppTheme.backgroundColor,

          body: SafeArea(
            child: Column(
              children: [
                // Top Section (AppBar content inside body)
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // App title + user email
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Collaborative To-Do',
                              style: TextStyle(
                                fontSize: isTablet ? 24.sp : 18.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (authVm.user != null)
                              Text(
                                authVm.user!.email ?? '',
                                style: TextStyle(
                                  fontSize: isTablet ? 18.sp : 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Logout button
                      IconButton(
                        icon: Icon(
                          Icons.logout,
                          size: isTablet ? 28.sp : 24.sp,
                        ),
                        onPressed: () async {
                          hideKeyboard(context);
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(
                                'Logout',
                                style: TextStyle(
                                  fontSize: isTablet ? 22.sp : 18.sp,
                                ),
                              ),
                              content: Text(
                                'Are you sure you want to logout?',
                                style: TextStyle(
                                  fontSize: isTablet ? 18.sp : 14.sp,
                                ),
                              ),
                              actions: [
                                CustomTextButton(
                                  text: 'Cancel',
                                  onPressed: () => Navigator.pop(ctx, false),
                                ),
                                CustomTextButton(
                                  text: 'Logout',
                                  onPressed: () => Navigator.pop(ctx, true),
                                ),
                              ],
                            ),
                          );
                          if (confirm ?? false) _logout();
                        },
                      ),
                    ],
                  ),
                ),
                Divider(thickness: 1, color: AppTheme.borderColor),
                Padding(
                  padding: EdgeInsets.all(isTablet ? 24 : 8),
                  child: Column(
                    children: [
                      InputField(
                        controller: _titleC,
                        label: 'Task title',
                        fontSize: isTablet ? 20 : 16,
                      ),
                      SizedBox(height: isTablet ? 16.h : 8.h),
                      InputField(
                        controller: _descC,
                        label: 'Description',
                        maxLines: 2,
                        fontSize: isTablet ? 18 : 14,
                      ),
                      SizedBox(height: isTablet ? 16.h : 8.h),
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              text: 'Add Task',
                              fontSize: isTablet ? 20 : 16,
                              paddingVertical: isTablet ? 16 : 12,
                              onPressed: _createTask,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(thickness: 1, color: AppTheme.borderColor),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (taskVm.isLoading) {
                        return Center(child: CircularProgressIndicator());
                      }

                      if (taskVm.errorMessage != null) {
                        return Center(
                          child: Text(
                            "Error loading tasks: ${taskVm.errorMessage}",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.errorColor,
                              fontSize: isTablet ? 18 : 14,
                            ),
                          ),
                        );
                      }

                      if (taskVm.tasks.isEmpty) {
                        return Center(
                          child: Text(
                            'No tasks yet',
                            style: TextStyle(fontSize: isTablet ? 18 : 14),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: taskVm.tasks.length,
                        itemBuilder: (context, index) {
                          final Task task = taskVm.tasks[index];
                          return TaskTile(
                            task: task,
                            onEdit: () => _showEditDialog(task, isTablet),
                            onShare: () => _showShareOptions(task, isTablet),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Responsive Edit Dialog
  void _showEditDialog(Task task, bool isTablet) {
    FocusScope.of(context).unfocus();
    final title = TextEditingController(text: task.title);
    final desc = TextEditingController(text: task.description);

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 15.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Edit Task',
                  style: TextStyle(fontSize: isTablet ? 22.sp : 18.sp),
                ),
                SizedBox(height: 16.h),
                InputField(
                  controller: title,
                  label: 'Title',
                  fontSize: isTablet ? 20 : 16,
                ),
                SizedBox(height: isTablet ? 16.h : 8.h),
                InputField(
                  controller: desc,
                  label: 'Description',
                  maxLines: 5,
                  fontSize: isTablet ? 18 : 14,
                ),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CustomTextButton(
                      text: 'Cancel',
                      onPressed: () {
                        Navigator.pop(ctx);
                        FocusScope.of(context).unfocus();
                      },
                    ),
                    CustomTextButton(
                      text: 'Save',
                      onPressed: () async {
                        final updatedTitle = title.text.trim();
                        final updatedDesc = desc.text.trim();

                        if (updatedTitle.isEmpty ||
                            updatedDesc.isEmpty ||
                            updatedTitle.length < 3 ||
                            updatedDesc.length < 3) {
                          showCustomSnackBar(
                            context,
                            "Both title and description must be at least 3 characters and not empty",
                            isError: true,
                          );
                          return;
                        }

                        final updated = task.copyWith(
                          title: updatedTitle,
                          description: updatedDesc,
                        );

                        await context.read<TaskViewModel>().updateTask(updated);

                        Navigator.pop(ctx);
                        FocusScope.of(context).unfocus();

                        showCustomSnackBar(
                          context,
                          "Task updated successfully",
                          isError: false,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Responsive Share Bottom Sheet
  void _showShareOptions(Task task, bool isTablet) {
    FocusScope.of(context).unfocus();

    final authVm = context.read<AuthViewModel>();
    final currentUserId = authVm.user?.uid;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final screenHeight = MediaQuery.of(context).size.height;

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 24.w : 16.w, // ✅ still keeps it full width
              vertical: 16.h,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Share Task',
                    style: TextStyle(
                      fontSize: isTablet ? 22.sp : 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: isTablet ? 16.h : 12.h),
                  ListTile(
                    leading: Icon(
                      Icons.email,
                      color: AppTheme.errorColor,
                      size: isTablet ? 28.sp : 24.sp,
                    ),
                    title: Text(
                      "Share via Email",
                      style: TextStyle(fontSize: isTablet ? 18.sp : 14.sp),
                    ),
                    onTap: () async {
                      final subject = Uri.encodeComponent(
                        'Shared Task: ${task.title}',
                      );
                      final body = Uri.encodeComponent(
                        'Task: ${task.title}\n\n${task.description}',
                      );
                      final emailUri = Uri.parse(
                        'mailto:?subject=$subject&body=$body',
                      );

                      if (await canLaunchUrl(emailUri)) {
                        await launchUrl(
                          emailUri,
                          mode: LaunchMode.externalApplication,
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("No email app found on this device"),
                          ),
                        );
                      }

                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.share,
                      color: AppTheme.primaryColor,
                      size: isTablet ? 28.sp : 24.sp,
                    ),
                    title: Text(
                      "Share via Other Apps",
                      style: TextStyle(fontSize: isTablet ? 18.sp : 14.sp),
                    ),
                    onTap: () {
                      final shareText =
                          "Task: ${task.title}\n\n${task.description}\n\nShared from Collaborative To-Do App";
                      Share.share(shareText, subject: task.title);
                      Navigator.pop(ctx);
                    },
                  ),
                  Divider(color: AppTheme.borderColor),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .where('uid', isNotEqualTo: currentUserId)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData) {
                        return Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: isTablet ? 24.h : 16.h,
                          ),
                          child: Center(
                            child: Text(
                              "No other users found.",
                              style: TextStyle(
                                fontSize: isTablet ? 18.sp : 14.sp,
                              ),
                            ),
                          ),
                        );
                      }

                      final users = snapshot.data!.docs;

                      final filteredUsers = users.where((doc) {
                        final user = doc.data() as Map<String, dynamic>;
                        final uid = user['uid'];
                        if (uid == task.ownerId) return false;
                        if (task.sharedWith.contains(uid)) return false;
                        return true;
                      }).toList();

                      if (filteredUsers.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: isTablet ? 24.h : 16.h,
                          ),
                          child: Center(
                            child: Text(
                              "No users found.",
                              style: TextStyle(
                                fontSize: isTablet ? 18.sp : 14.sp,
                              ),
                            ),
                          ),
                        );
                      }

                      return ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: screenHeight * (isTablet ? 0.5 : 0.4),
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user =
                                filteredUsers[index].data()
                                    as Map<String, dynamic>;
                            final email = user['email'] ?? "No Email";
                            final uid = user['uid'];

                            return ListTile(
                              leading: Icon(
                                Icons.person,
                                size: isTablet ? 28.sp : 24.sp,
                              ),
                              title: Text(
                                email,
                                style: TextStyle(
                                  fontSize: isTablet ? 18.sp : 14.sp,
                                ),
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  Icons.send,
                                  color: AppTheme.primaryColor,
                                  size: isTablet ? 28.sp : 24.sp,
                                ),
                                onPressed: () async {
                                  hideKeyboard(context);
                                  await context
                                      .read<TaskViewModel>()
                                      .shareWithUser(task, uid);
                                  if (ctx.mounted) Navigator.pop(ctx);
                                },
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
