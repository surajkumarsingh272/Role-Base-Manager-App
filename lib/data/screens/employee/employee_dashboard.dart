import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/task_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../admin/comments_screen.dart';
import '../auth/login_screen.dart';

class EmployeeDashboard extends StatelessWidget {
  const EmployeeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final taskProvider = Provider.of<TaskProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "My Tasks",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              "Employee Dashboard",
              style: TextStyle(
                color: Colors.white60,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: taskProvider.getEmployeeTasks(auth.currentUser!.uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1565C0)),
            );
          }

          if (snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task_alt, size: 70, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    "No Assigned Tasks",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }

          var tasks = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];

              Color statusColor;
              bool isChecked = false;

              switch (task.status) {
                case "Pending":
                  statusColor = Colors.yellow;
                  isChecked = false;
                  break;
                case "In Progress":
                  statusColor = Colors.blue;
                  isChecked = true;
                  break;
                case "Completed":
                  statusColor = Colors.green;
                  isChecked = true;
                  break;
                default:
                  statusColor = Colors.grey;
                  isChecked = false;
              }

              Color badgeBg;
              Color badgeText;
              IconData statusIcon;
              switch (task.status) {
                case "Pending":
                  badgeBg = const Color(0xFFFFF8E1);
                  badgeText = const Color(0xFFF9A825);
                  statusIcon = Icons.hourglass_empty_rounded;
                  break;
                case "In Progress":
                  badgeBg = const Color(0xFFE3F2FD);
                  badgeText = const Color(0xFF1565C0);
                  statusIcon = Icons.autorenew_rounded;
                  break;
                case "Completed":
                  badgeBg = const Color(0xFFE8F5E9);
                  badgeText = const Color(0xFF2E7D32);
                  statusIcon = Icons.check_circle_rounded;
                  break;
                default:
                  badgeBg = Colors.grey.shade100;
                  badgeText = Colors.grey;
                  statusIcon = Icons.help_outline;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [

                      Checkbox(
                        value: isChecked,
                        fillColor: MaterialStateProperty.all(statusColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                        onChanged: (value) async {
                          String newStatus;
                          if (task.status == "Pending") {
                            newStatus = "In Progress";
                          } else if (task.status == "In Progress") {
                            newStatus = "Completed";
                          } else {
                            newStatus = "Pending";
                          }
                          await taskProvider.updateStatus(task.id, newStatus);
                        },
                      ),

                      const SizedBox(width: 8),


                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1A1A2E),
                                decoration: task.status == "Completed"
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(statusIcon, size: 12, color: badgeText),
                                  const SizedBox(width: 4),
                                  Text(
                                    task.status,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: badgeText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Comment button
                      IconButton(
                        icon: const Icon(Icons.comment, color: Colors.orange),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CommentsScreen(task: task),
                            ),
                          );
                        },
                      ),


                      if (task.status != "Completed")
                        IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed: () async {
                            await taskProvider.updateStatus(task.id, "Completed");
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}