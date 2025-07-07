import 'package:flutter/material.dart';
import 'pages/signup_page.dart';
import 'pages/login_page.dart';
import 'pages/forgot_password_page.dart';
import 'package:recipe_app/pages/home_page.dart';
import 'pages/add_recipe_page.dart';
import 'pages/profile_page.dart';
import 'pages/favorite_page.dart';
import 'pages/user_list_page.dart';
// import 'pages/app_drawer.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/signup': (context) => SignUpPage(),
  '/login': (context) => LoginPage(),
  '/forgot-password': (context) => ForgotPasswordPage(),
  '/home': (context) => HomePage(),
  '/add-recipe': (context) => AddRecipePage(),
  '/profile': (context) => ProfilePage(),
  '/favorites': (context) => FavoritePage(),
  '/user-list': (context) => const UserListPage(),
  // '/app-drawer': (context) => const AppDrawer(),

};
