import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  final String userName;
  final String role;

  const AppDrawer({
    super.key,
    required this.userName,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(userName),
            accountEmail: Text(role == 'admin' ? 'ผู้ดูแลระบบ' : 'ผู้ใช้ทั่วไป'),
            currentAccountPicture: CircleAvatar(
              child: Text(userName.isNotEmpty ? userName[0] : '?'),
            ),
          ),
          ListTile(
            leading: Icon(Icons.home),
            title: Text('หน้าแรก'),
            onTap: () => Navigator.pushReplacementNamed(context, '/home'),
          ),
          ListTile(
            leading: Icon(Icons.favorite),
            title: Text('รายการโปรด'),
            onTap: () => Navigator.pushNamed(context, '/favorites'),
          ),
          ListTile(
            leading: Icon(Icons.person),
            title: Text('โปรไฟล์ของฉัน'),
            onTap: () => Navigator.pushNamed(context, '/profile'),
          ),
          if (role == 'admin') ...[
            Divider(),
            ListTile(
              leading: Icon(Icons.add),
              title: Text('เพิ่มสูตรอาหาร'),
              onTap: () => Navigator.pushNamed(context, '/add-recipe'),
            ),
            ListTile(
              leading: Icon(Icons.group),
              title: Text('ผู้ใช้ทั้งหมด'),
              onTap: () => Navigator.pushNamed(context, '/user-list'),
            ),
          ],
          Divider(),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text('ออกจากระบบ'),
            onTap: () {
              // ตัวอย่าง sign out และไปหน้า login
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
          ),
        ],
      ),
    );
  }
}
