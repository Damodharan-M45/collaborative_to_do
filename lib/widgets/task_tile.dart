import 'package:collaborative_to_do/models/task_model.dart';
import 'package:flutter/material.dart';
import 'package:resize/resize.dart';
import '../config/app_theme.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onEdit;
  final VoidCallback onShare;

  const TaskTile({
    super.key,
    required this.task,
    required this.onEdit,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 6.h, horizontal: 12.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.w)),
      shadowColor: Colors.black.withOpacity(0.2),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        leading: Container(
          width: 12.w,
          height: 12.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: task.completed
                ? AppTheme.primaryColor.withOpacity(0.7)
                : Colors.redAccent,
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: task.completed ? Colors.grey : Colors.black87,
            decoration: task.completed ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          task.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14.sp,
            color: task.completed ? Colors.grey[600] : Colors.black54,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: onShare,
              borderRadius: BorderRadius.circular(30.w),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryColor.withOpacity(0.1),
                ),
                child: Icon(
                  Icons.share,
                  color: AppTheme.primaryColor,
                  size: 20.sp,
                ),
              ),
            ),
            SizedBox(width: 15.w),
            InkWell(
              onTap: onEdit,
              borderRadius: BorderRadius.circular(30.w),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.orange.withOpacity(0.1),
                ),
                child: Icon(Icons.edit, color: Colors.orange, size: 20.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
