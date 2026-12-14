import 'account.dart';
import 'diary_web.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const SchoolApp());
class SchoolApp extends StatelessWidget {
  const SchoolApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'School OS', debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: Colors.black,
      colorScheme: const ColorScheme.dark(primary: Colors.white, onPrimary: Colors.black, surface: Colors.black),
      textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Roboto'),
    ), home: const Diary());
}
class Diary extends StatefulWidget { const Diary({super.key}); @override State<Diary> createState()=>_DiaryState(); }
class _DiaryState extends State<Diary> with SingleTickerProviderStateMixin {
  int tab=0, day=0, filter=0, gradeFilter=0;
  bool ready=false;
  SharedPreferences? prefs;
  late final AnimationController pulse;
  final names=['Стена','ДЗ','Уроки','Оценки','Дневник'];
  final navIcons=[Icons.dashboard_outlined,Icons.menu_book_outlined,Icons.calendar_month_outlined,Icons.star_border_rounded,Icons.language_rounded];
  final days=['Пн','Вт','Ср','Чт','Пт','Сб','Вс'];
  List<Map<String,dynamic>> items=[];
  @override void initState(){super.initState();pulse=AnimationController(vsync:this,duration:const Duration(seconds:5))..repeat();load();}
  @override void dispose(){pulse.dispose();super.dispose();}
  Future<void> load() async {final p=await SharedPreferences.getInstance();final raw=p.getString('items');if(!mounted)return;setState((){prefs=p;try{items=raw==null?[]:List<Map<String,dynamic>>.from((jsonDecode(raw) as List).map((e)=>Map<String,dynamic>.from(e)));}catch(_){items=[];}ready=true;});}
  Future<void> save() async {await prefs?.setString('items',jsonEncode(items));}
  void change(VoidCallback fn){setState(fn);save();}
  void selectTab(int index){if(index==tab)return;setState(()=>tab=index);}
  Future<void> add() async {
    final a=TextEditingController(),b=TextEditingController();int selectedDay=day,urgency=1;final type=tab;
    final result=await showModalBottomSheet<bool>(context:context,isScrollControlled:true,backgroundColor:const Color(0xff111111),shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(30))),builder:(ctx)=>StatefulBuilder(builder:(ctx,update)=>Padding(padding:EdgeInsets.fromLTRB(24,18,24,MediaQuery.viewInsetsOf(ctx).bottom+28),child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[Center(child:Container(width:42,height:4,decoration:BoxDecoration(color:Colors.white38,borderRadius:BorderRadius.circular(8)))),const SizedBox(height:24),Text('Добавить: ${names[type]}',style:const TextStyle(fontSize:26,fontWeight:FontWeight.w800)),const SizedBox(height:22),TextField(controller:a,autofocus:true,decoration:InputDecoration(labelText:type==0?'Заголовок':'Предмет',border:const OutlineInputBorder())),const SizedBox(height:14),TextField(controller:b,keyboardType:type==3?TextInputType.number:TextInputType.multiline,maxLines:type==3?1:3,decoration:InputDecoration(labelText:['Заметка','Задание','Время и кабинет','Оценка (1–5)'][type],border:const OutlineInputBorder())),if(type==2)...[const SizedBox(height:12),DropdownButton<int>(value:selectedDay,isExpanded:true,items:List.generate(7,(i)=>DropdownMenuItem(value:i,child:Text(days[i]))),onChanged:(v)=>update(()=>selectedDay=v!))],if(type==1)...[const SizedBox(height:16),const Text('Приоритет'),const SizedBox(height:8),_choices(['Не горит','Обычно','Срочно'],urgency,(i)=>update(()=>urgency=i))],const SizedBox(height:24),Row(children:[Expanded(child:OutlinedButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Отмена'))),const SizedBox(width:12),Expanded(child:FilledButton(onPressed:(){if(a.text.trim().isEmpty||b.text.trim().isEmpty)return;if(type==3&&!['1','2','3','4','5'].contains(b.text.trim()))return;Navigator.pop(ctx,true);},style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:Colors.black),child:const Text('Сохранить')))])])))));
    if(result==true&&mounted)change(()=>items.add({'type':type,'title':a.text.trim(),'body':b.text.trim(),'day':selectedDay,'done':false,'urgency':urgency,'date':DateTime.now().toIso8601String()}));a.dispose();b.dispose();
  }
  Widget _choices(List<String> labels, int selected, ValueChanged<int> onTap) =>
      Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white38),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Row(
          children: List.generate(
            labels.length,
            (i) => Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  color: selected == i ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(36),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(36),
                  onTap: () => onTap(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected == i ? Colors.black : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
  Widget _animatedNav() => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: Colors.black, border: Border.all(color: Colors.white38), borderRadius: BorderRadius.circular(36)),
    child: Row(children: List.generate(names.length, (i) => Expanded(child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => selectTab(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 1),
        decoration: BoxDecoration(color: tab == i ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(32)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedScale(scale: tab == i ? 1.12 : 1, duration: const Duration(milliseconds: 280), curve: Curves.easeOutBack,
            child: Icon(navIcons[i], size: 20, color: tab == i ? Colors.black : Colors.white60)),
          const SizedBox(height: 3),
          FittedBox(fit: BoxFit.scaleDown, child: Text(names[i], maxLines: 1, style: TextStyle(
            fontSize: 10, fontWeight: tab == i ? FontWeight.w800 : FontWeight.w600,
            color: tab == i ? Colors.black : Colors.white70))),
        ]),
      ),
    )))),
  );
  Widget _circleDays() => SizedBox(
    height: 84,
    child: Row(children: List.generate(7, (i) => Expanded(child: GestureDetector(
      onTap: () => setState(() => day = i),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 280), curve: Curves.easeOutBack,
          width: day == i ? 49 : 43, height: day == i ? 49 : 43,
          decoration: BoxDecoration(shape: BoxShape.circle,
            color: day == i ? Colors.white : const Color(0xff111111),
            border: Border.all(color: day == i ? Colors.white : Colors.white54, width: 1.3)),
          child: Center(child: Text(days[i], style: TextStyle(
            color: day == i ? Colors.black : Colors.white,
            fontWeight: FontWeight.w800, fontSize: 13))),
        ),
        const SizedBox(height: 7),
        AnimatedContainer(duration: const Duration(milliseconds: 220),
          width: day == i ? 17 : 4, height: 3,
          decoration: BoxDecoration(color: day == i ? Colors.white : Colors.white24,
            borderRadius: BorderRadius.circular(4))),
      ]),
    )))),
  );
  Widget _lessonBubbles(List<Map<String,dynamic>> lessons) {
    if (lessons.isEmpty) return _empty();
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final diameter = math.min(154.0, math.max(100.0, width * .39));
      final stepX = math.max(78.0, (width - diameter) / 2);
      final stepY = diameter * .77;
      final height = diameter + stepY * (lessons.length - 1) + 22;
      return SingleChildScrollView(child: SizedBox(height: height, width: width,
        child: Stack(children: List.generate(lessons.length, (i) {
          final e = lessons[i];
          final left = (i % 3 == 0) ? 0.0 : (i % 3 == 1 ? stepX : width - diameter);
          final top = i * stepY;
          return AnimatedPositioned(
            key: ValueKey(e['date'] ?? i),
            duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic,
            left: left, top: top,
            child: GestureDetector(onLongPress: () => _showLessonDetails(e),
              child: Container(width: diameter, height: diameter,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  color: i.isEven ? Colors.white : const Color(0xffededed),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [BoxShadow(color: Colors.white.withValues(alpha: .13), blurRadius: 18)]),
                child: Padding(padding: const EdgeInsets.all(14), child: Column(
                  mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('${i + 1} УРОК', style: const TextStyle(color: Colors.black54,
                      fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    const SizedBox(height: 5),
                    Text('${e['title'] ?? ''}', textAlign: TextAlign.center, maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black, fontSize: 19,
                        fontWeight: FontWeight.w900)),
                    const SizedBox(height: 5),
                    Text('${e['body'] ?? ''}', textAlign: TextAlign.center,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black54, fontSize: 11)),
                  ])),
              )),
          );
        })),
      ));
    });
  }
  void _showLessonDetails(Map<String,dynamic> lesson) {
    showModalBottomSheet<void>(context: context,
      backgroundColor: const Color(0xff161616),
      builder: (ctx) => SafeArea(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${lesson['title'] ?? ''}', style: const TextStyle(fontSize: 24,
            fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text('${lesson['body'] ?? ''}', style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 20),
          TextButton.icon(onPressed: () { Navigator.pop(ctx); change(() => items.remove(lesson)); },
            icon: const Icon(Icons.delete_outline), label: const Text('Удалить урок')),
        ])),
      )));
  }
  Widget _tile(Map<String,dynamic> e){final done=e['done']==true;return Dismissible(key:ValueKey('${e['date']}_${items.indexOf(e)}'),direction:DismissDirection.endToStart,background:Container(margin:const EdgeInsets.only(bottom:10),alignment:Alignment.centerRight,padding:const EdgeInsets.only(right:22),decoration:BoxDecoration(color:Colors.red.shade900,borderRadius:BorderRadius.circular(22)),child:const Icon(Icons.delete_outline)),onDismissed:(_)=>change(()=>items.remove(e)),child:AnimatedContainer(duration:const Duration(milliseconds:300),margin:const EdgeInsets.only(bottom:10),decoration:BoxDecoration(color:const Color(0xff0d0d0d),border:Border.all(color:Colors.white38),borderRadius:BorderRadius.circular(23)),child:ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:14,vertical:7),leading:tab==1?GestureDetector(onTap:()=>change(()=>e['done']=!done),child:AnimatedContainer(duration:const Duration(milliseconds:220),width:28,height:28,decoration:BoxDecoration(color:done?Colors.white:Colors.transparent,shape:BoxShape.circle,border:Border.all(color:Colors.white)),child:done?const Icon(Icons.check,color:Colors.black,size:19):null)):null,title:Text(e['title']??'',style:TextStyle(fontWeight:FontWeight.bold,decoration:done?TextDecoration.lineThrough:null)),subtitle:Padding(padding:const EdgeInsets.only(top:5),child:Text(e['body']??'',style:const TextStyle(color:Colors.white70))),trailing:PopupMenuButton<String>(icon:const Icon(Icons.more_horiz),onSelected:(value){if(value=='delete')change(()=>items.remove(e));},itemBuilder:(_)=>[const PopupMenuItem(value:'delete',child:Text('Удалить'))]))));}
  Widget _grades(List<Map<String,dynamic>> visible){final subjects=<String,List<Map<String,dynamic>>>{};for(final e in visible){subjects.putIfAbsent(e['title'],()=>[]).add(e);}if(subjects.isEmpty)return _empty();return ListView(children:[for(final s in subjects.entries)Container(margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.all(19),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(25)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s.key.toUpperCase(),style:const TextStyle(color:Colors.black,fontSize:13,fontWeight:FontWeight.w800,letterSpacing:1.5)),const SizedBox(height:8),Text('Средний балл ${(s.value.fold<int>(0,(n,e)=>n+(int.tryParse('${e['body']}')??0))/s.value.length).toStringAsFixed(2)}',style:const TextStyle(color:Colors.black,fontSize:16)),const Divider(color:Colors.black26),...s.value.reversed.map((e)=>Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(children:[Text('${e['body']}',style:const TextStyle(color:Colors.black,fontSize:21,fontWeight:FontWeight.bold)),const Spacer(),TextButton(onPressed:()=>change(()=>items.remove(e)),child:const Text('Удалить',style:TextStyle(color:Colors.black54)))])))]))]);}
  Widget _empty()=>Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.auto_awesome_outlined,color:Colors.white38,size:34),const SizedBox(height:16),Text(tab==0?'Здесь будут твои заметки':'Пока ничего нет',style:const TextStyle(color:Colors.white70,fontSize:16)),const SizedBox(height:6),const Text('Нажми +, чтобы добавить',style:TextStyle(color:Colors.white38,fontSize:13))]));
  Widget _header()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Center(child:OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AccountPage())),icon:const Icon(Icons.circle,size:8),label:const Text('School OS · Офлайн'),style:OutlinedButton.styleFrom(foregroundColor:Colors.white,side:const BorderSide(color:Colors.white54),shape:const StadiumBorder(),padding:const EdgeInsets.symmetric(horizontal:25,vertical:13)))),const SizedBox(height:20),if(tab==0)SizedBox(height:92,child:AnimatedBuilder(animation:pulse,builder:(ctx,_)=>CustomPaint(painter:_DotPainter(pulse.value),size:const Size(double.infinity,92)))),AnimatedSwitcher(duration:const Duration(milliseconds:280),transitionBuilder:(child,anim)=>FadeTransition(opacity:anim,child:SlideTransition(position:Tween<Offset>(begin:const Offset(0,.15),end:Offset.zero).animate(anim),child:child)),child:Text(['Стена','Домашка','Уроки','Оценки','Дневник.ру'][tab],key:ValueKey(tab),style:const TextStyle(fontSize:38,fontWeight:FontWeight.w900,letterSpacing:-1))),const SizedBox(height:14),if(tab==1)_choices(['Активные','Все','Готово'],filter,(i)=>setState(()=>filter=i)),if(tab==2)_circleDays(),if(tab==3)_choices(['По предметам','По датам'],gradeFilter,(i)=>setState(()=>gradeFilter=i)),const SizedBox(height:12)]);
  @override Widget build(BuildContext context){final visible=items.where((e)=>e['type']==tab&&(tab!=2||e['day']==day)&&(tab!=1||filter==1||(filter==0?e['done']!=true:e['done']==true))).toList();if(tab==3&&gradeFilter==1)visible.sort((a,b)=>('${b['date']}').compareTo('${a['date']}'));return Scaffold(body:SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(16,12,16,14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[_header(),Expanded(child:!ready?const Center(child:CircularProgressIndicator(color:Colors.white)):AnimatedSwitcher(duration:const Duration(milliseconds:350),switchInCurve:Curves.easeOut,transitionBuilder:(child,animation)=>FadeTransition(opacity:animation,child:child),child:KeyedSubtree(key:ValueKey('$tab-$day-$filter-$gradeFilter-${visible.length}'),child:tab==4?const DiaryWebPage():tab==3&&gradeFilter==0?_grades(visible):tab==2?_lessonBubbles(visible):visible.isEmpty?_empty():ListView.builder(itemCount:visible.length,itemBuilder:(ctx,i)=>_tile(visible[i]))))),const SizedBox(height:10),Row(children:[Expanded(child:_animatedNav()),const SizedBox(width:10),AnimatedBuilder(animation:pulse,builder:(ctx,_)=>Transform.rotate(angle:math.sin(pulse.value*math.pi*2)*.035,child:FloatingActionButton.small(heroTag:'add',onPressed:ready&&tab!=4?add:null,backgroundColor:Colors.white,foregroundColor:Colors.black,shape:const CircleBorder(),child:AnimatedSwitcher(duration:const Duration(milliseconds:240),child:Icon(tab==4?Icons.language_rounded:Icons.add,key:ValueKey(tab==4),size:28)))))])]))));}
}
class _DotPainter extends CustomPainter {final double phase;_DotPainter(this.phase);@override void paint(Canvas canvas,Size size){final p=Paint()..color=Colors.white;for(int i=0;i<95;i++){final x=(i*67.7+math.sin(phase*math.pi*2+i)*6)%size.width;final y=(i*23.9+math.cos(i*1.7+phase*math.pi*2)*7)%size.height;p.color=Colors.white.withValues(alpha:.14+.7*(.5+.5*math.sin(i+phase*math.pi*2)));canvas.drawCircle(Offset(x,y),i%9==0?2.3:1.1,p);}}@override bool shouldRepaint(covariant _DotPainter old)=>old.phase!=phase;}
