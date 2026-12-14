import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
class AccountPage extends StatelessWidget {
 const AccountPage({super.key});
 Future<void> open(BuildContext context, String url) async {
  try { if(await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) return; } catch (_) {}
  if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не удалось открыть браузер')));
 }
 @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Школьный аккаунт')),body: ListView(padding: const EdgeInsets.all(24),children:[
 const Icon(Icons.school_outlined,size:64), const SizedBox(height:24),
 const Text('Дневник.ру',style:TextStyle(fontSize:32,fontWeight:FontWeight.bold)),
 const ListTile(leading:Icon(Icons.link_off),title:Text('Аккаунт не подключён'),subtitle:Text('Автоматическая синхронизация пока недоступна')),
 FilledButton(onPressed:()=>open(context,'https://login.dnevnik.ru/login'),child:const Text('Войти через Дневник.ру')),
 OutlinedButton(onPressed:()=>open(context,'https://login.dnevnik.ru/login'),child:const Text('Войти через Госуслуги')),
 const Text('Для входа через Госуслуги выбери соответствующую кнопку и регион на официальной странице.'),
 const SizedBox(height:12), const Text('Вход выполняется в официальном браузере. School OS не получает пароль или токен. Вход на сайте пока не подключает аккаунт к приложению.'),
 OutlinedButton(onPressed:()=>Navigator.pop(context),child:const Text('Продолжить офлайн')),
 TextButton(onPressed:()=>open(context,'https://support.dnevnik.ru/'),child:const Text('Поддержка Дневник.ру')),
 ]));
}
