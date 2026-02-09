import 'dart:io';

import 'package:bringessesellerapp/config/constant/sharedpreference_helper.dart';
import 'package:bringessesellerapp/presentation/screen/home/dashboard_screen.dart';
import 'package:bringessesellerapp/presentation/screen/home/notfication_screen.dart';
import 'package:bringessesellerapp/presentation/screen/home/order_screen.dart';
import 'package:bringessesellerapp/presentation/screen/home/promotion.dart';
import 'package:bringessesellerapp/presentation/screen/home/shop_screen.dart';
import 'package:bringessesellerapp/presentation/screen/profile/bloc/view_profile_cubit.dart';
import 'package:bringessesellerapp/presentation/screen/profile/bloc/view_profile_state.dart';
import 'package:bringessesellerapp/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bringessesellerapp/config/themes.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';

class BottomNavBar extends StatefulWidget {
  final Widget child;
  const BottomNavBar({super.key, required this.child});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _selectedIndex = 0;
  late SharedPreferenceHelper sharedPreferenceHelper;
  String? paymentStatus;

  @override
  void initState() {
    sharedPreferenceHelper = SharedPreferenceHelper();
    sharedPreferenceHelper.init();
    context.read<ViewProfileCubit>().login();
    super.initState();
  }

  // routes list (dynamic)
  List<String> get _routes {
    return [
      '/dashboard',
      if (Platform.isAndroid) '/promotion',
      '/orders',
      '/notification',
      '/store',
    ];
  }

  // nav items list (dynamic)
  List<BottomNavigationBarItem> _navItems() {
    List<BottomNavigationBarItem> items = [
      BottomNavigationBarItem(
        icon: Image.asset(
          'assets/icons/dashboards.png',
          height: 20.h,
          color: AppTheme.graycolor,
        ),
        activeIcon: Image.asset(
          'assets/icons/dashboards (1).png',
          height: 20.h,
          color: AppTheme.primaryColor,
        ),
        label: 'Dashboard',
      ),
    ];

    if (Platform.isAndroid) {
      items.add(
        BottomNavigationBarItem(
          icon: Image.asset(
            'assets/icons/promotion.png',
            height: 22.h,
            color: AppTheme.graycolor,
          ),
          activeIcon: Image.asset(
            'assets/icons/marketing (1).png',
            height: 22.h,
            color: AppTheme.primaryColor,
          ),
          label: 'Promotion',
        ),
      );
    }

    items.addAll([
      BottomNavigationBarItem(
        icon: Image.asset(
          'assets/icons/box.png',
          height: 22.h,
          color: paymentStatus != 'true'
              ? AppTheme.graycolor.withOpacity(0.5)
              : AppTheme.graycolor,
        ),
        activeIcon: Image.asset(
          height: 18.h,
          'assets/icons/box (1).png',
          color: paymentStatus != 'true'
              ? AppTheme.graycolor.withOpacity(0.5)
              : AppTheme.primaryColor,
        ),
        label: 'Order',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.notifications_none, size: 25.sp),
        activeIcon: Icon(Icons.notifications, size: 25.sp),
        label: 'Notification',
      ),
      BottomNavigationBarItem(
        icon: Icon(
          Icons.store_outlined,
          color: paymentStatus != 'true'
              ? AppTheme.graycolor.withOpacity(0.5)
              : null,
        ),
        activeIcon: Icon(
          Icons.store,
          color: paymentStatus != 'true'
              ? AppTheme.graycolor.withOpacity(0.5)
              : null,
        ),
        label: 'Store',
      ),
    ]);

    return items;
  }

  void _onItemTapped(int index, BuildContext context) {
    // Payment restricted pages:
    // Orders = '/orders'
    // Store = '/store'
    if (paymentStatus != 'true') {
      if (_routes[index] == '/orders' || _routes[index] == '/store') {
        Fluttertoast.showToast(
          msg: "Add payment to activate your account",
          backgroundColor: Colors.white,
          textColor: Colors.black,
          toastLength: Toast.LENGTH_SHORT,
        );
        return;
      }
    }

    setState(() => _selectedIndex = index);
    context.go(_routes[index]);
  }

  Widget _getBody() {
    String route = _routes[_selectedIndex];

    // Restricted pages
    if (paymentStatus != 'true' &&
        (route == '/orders' || route == '/store')) {
      return const DashboardScreen();
    }

    switch (route) {
      case '/dashboard':
        return const DashboardScreen();
      case '/promotion':
        return const PromotionScreen();
      case '/orders':
        return const OrderScreen();
      case '/notification':
        return const NotficationScreen();
      case '/store':
        return const ShopScreen();
      default:
        return const DashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<ViewProfileCubit, ViewProfileState>(
        listener: (context, state) {
          if (state.networkStatusEnum == NetworkStatusEnum.loaded) {
            if (state.viewProfile.status == 'true') {
              paymentStatus = state.viewProfile.result!.paymentStatus;
            }
          }
        },
        builder: (context, state) {
          return _getBody();
        },
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).focusColor,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => _onItemTapped(index, context),
          backgroundColor: Theme.of(context).cardColor,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: AppTheme.graycolor,
          items: _navItems(),
        ),
      ),
    );
  }
}
