import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const GamovexApp());

const bg = Color(0xFF080B16), panel = Color(0xFF12182A), purple = Color(0xFF8B5CF6), cyan = Color(0xFF22D3EE);
const appVersion = '1.0.2';
const supportWhatsApp = 'https://wa.me/201201783206';

class GamovexApp extends StatelessWidget {
  const GamovexApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'GAMOVEX', theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: bg, colorScheme: const ColorScheme.dark(primary: purple, secondary: cyan),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
    ), home: const HomePage());
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> {
  int tab=0; List<Map<String,String>> ads=[]; List<String> posts=[]; List<String> savedCodes=[]; final search=TextEditingController();
  @override void initState(){super.initState(); _load();}
  Future<void> _load() async { final p=await SharedPreferences.getInstance(); setState(() { ads=(jsonDecode(p.getString('ads')??'[]') as List).map((e)=>Map<String,String>.from(e)).toList(); posts=List<String>.from(jsonDecode(p.getString('posts')??'[]')); savedCodes=List<String>.from(jsonDecode(p.getString('saved_codes')??'[]')); }); }
  Future<void> _save() async {final p=await SharedPreferences.getInstance(); await p.setString('ads',jsonEncode(ads)); await p.setString('posts',jsonEncode(posts)); await p.setString('saved_codes',jsonEncode(savedCodes));}
  void _addAd() { final title=TextEditingController(), price=TextEditingController(), desc=TextEditingController(); showDialog(context:context,builder:(_)=>AlertDialog(backgroundColor:panel,title:const Text('إضافة إعلان'),content:SingleChildScrollView(child:Column(children:[TextField(controller:title,decoration:const InputDecoration(labelText:'اسم المنتج أو الخدمة')),const SizedBox(height:10),TextField(controller:price,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'السعر (اختياري)')),const SizedBox(height:10),TextField(controller:desc,maxLines:3,decoration:const InputDecoration(labelText:'التفاصيل'))])),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('إلغاء')),FilledButton(onPressed:(){if(title.text.trim().isEmpty)return; setState(()=>ads.insert(0,{'title':title.text.trim(),'price':price.text.trim(),'desc':desc.text.trim()}));_save();Navigator.pop(context);},child:const Text('نشر محليًا'))])); }
  void _addPost(){final c=TextEditingController();showDialog(context:context,builder:(_)=>AlertDialog(backgroundColor:panel,title:const Text('منشور جديد'),content:TextField(controller:c,maxLines:4,decoration:const InputDecoration(hintText:'اكتب منشورك...')),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('إلغاء')),FilledButton(onPressed:(){if(c.text.trim().isEmpty)return;setState(()=>posts.insert(0,c.text.trim()));_save();Navigator.pop(context);},child:const Text('نشر'))]));}
  @override Widget build(BuildContext context){final pages=[_dashboard(),_games(),_market(),_learn(),_community(),_vpn(),_support(),_settings()];return Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(backgroundColor:bg,title:Row(children:[Image.asset('assets/images/gamovex_logo.png',width:34,height:34),const SizedBox(width:8),const Text('GAMOVEX',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:2,color:cyan))]),actions:[IconButton(tooltip:'الإعدادات',onPressed:()=>setState(()=>tab=7),icon:const Icon(Icons.settings_outlined)),IconButton(onPressed:()=>_showAbout(),icon:const Icon(Icons.info_outline))]),body:SafeArea(child:pages[tab]),bottomNavigationBar:NavigationBar(backgroundColor:panel,indicatorColor:purple.withValues(alpha: .25),selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [NavigationDestination(icon:Icon(Icons.grid_view),label:'الرئيسية'),NavigationDestination(icon:Icon(Icons.sports_esports),label:'الألعاب'),NavigationDestination(icon:Icon(Icons.storefront),label:'السوق'),NavigationDestination(icon:Icon(Icons.school),label:'التعليم'),NavigationDestination(icon:Icon(Icons.groups),label:'المجتمع'),NavigationDestination(icon:Icon(Icons.shield),label:'VPN'),NavigationDestination(icon:Icon(Icons.support_agent),label:'الدعم')])));}
  Widget _dashboard()=>ListView(padding:const EdgeInsets.all(18),children:[Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(colors:[Color(0xFF25164A),Color(0xFF102C45)])),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('عالمك الرقمي يبدأ من هنا',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),SizedBox(height:8),Text('اكتشف الألعاب، تعلّم مهارات جديدة، وتواصل مع مجتمعك.')]),),const SizedBox(height:20),_sectionTitle('استكشف GAMOVEX'),GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:1.45,crossAxisSpacing:12,mainAxisSpacing:12,children:[_tile('ألعاب الكمبيوتر','محرك المحاكاة للكمبيوتر',Icons.desktop_windows,()=>setState(()=>tab=1)),_tile('ألعاب الموبايل','اكتشف ألعاب Android',Icons.phone_android,()=>setState(()=>tab=1)),_tile('السوق','بيع وشراء الإعلانات',Icons.store,()=>setState(()=>tab=2)),_tile('التعليم','ابحث عن فيديوهات تعليمية',Icons.menu_book,()=>setState(()=>tab=3)),_tile('المجتمع','شارك أفكارك',Icons.forum,()=>setState(()=>tab=4)),_tile('مركز المحاكي','أدوات وروابط Windows',Icons.gamepad,()=>_emulator()),_tile('VPN للموبايل والكمبيوتر','روابط رسمية للحماية والخصوصية',Icons.shield,()=>setState(()=>tab=5)),_tile('الدعم الفني','تواصل معنا مباشرة عبر واتساب',Icons.support_agent,()=>setState(()=>tab=6))]),const SizedBox(height:16),_sectionTitle('ملاحظة'),const Text('يعمل التطبيق حاليًا بوضع محلي على هذا الجهاز. مزامنة الحسابات والرسائل بين المستخدمين تحتاج خادمًا حقيقيًا يتم ربطه لاحقًا.')]);
  Widget _games()=>ListView(padding:const EdgeInsets.all(18),children:[_sectionTitle('مكتبة الألعاب'),const Text('اختر نوع الألعاب لعرض المصادر الرسمية. لا يتم استضافة ملفات ألعاب غير مرخّصة.'),const SizedBox(height:14),_tile('ألعاب Android','افتح متجر Google Play',Icons.android,()=>_open('https://play.google.com/store/games')),const SizedBox(height:12),_tile('ألعاب الكمبيوتر','اكتشف الألعاب على Steam',Icons.computer,()=>_open('https://store.steampowered.com')),const SizedBox(height:12),_tile('محاكي الكمبيوتر','GameLoop وGoogle Play Games',Icons.gamepad,()=>_emulator()),const SizedBox(height:12),_tile('BlueStacks','الموقع الرسمي للمحاكي',Icons.window,()=>_open('https://www.bluestacks.com'))]);
  Widget _market()=>ListView(padding:const EdgeInsets.all(18),children:[Row(children:[Expanded(child:_sectionTitle('السوق')),FilledButton.icon(onPressed:_addAd,icon:const Icon(Icons.add),label:const Text('إعلان'))]),const Text('الإعلانات التي تنشئها هنا محفوظة على جهازك فقط حتى يتم ربط خادم المنصة.'),const SizedBox(height:12),if(ads.isEmpty)const _Empty('لا توجد إعلانات بعد','ابدأ بإضافة أول إعلان.') else ...ads.map((a)=>_card(a['title']??'',a['desc']??'',a['price']??''))]);
  Widget _learn()=>ListView(padding:const EdgeInsets.all(18),children:[_sectionTitle('التعليم'),const Text('ابحث عن درس أو موضوع، وسيتم فتح نتائج YouTube مباشرة.'),const SizedBox(height:16),TextField(controller:search,onSubmitted:_youtube,decoration:InputDecoration(hintText:'مثال: تعلم البرمجة بلغة Python',prefixIcon:const Icon(Icons.search),suffixIcon:IconButton(icon:const Icon(Icons.play_arrow),onPressed:()=>_youtube(search.text)))),const SizedBox(height:14),_tile('YouTube التعليمي','البحث عن فيديوهات مناسبة',Icons.ondemand_video,()=>_youtube(search.text.isEmpty?'تعليم وبرمجة':search.text)),const SizedBox(height:12),_tile('مهارات البرمجة','ابحث عن كورسات برمجة',Icons.code,()=>_youtube('تعلم البرمجة من الصفر'))]);
  Widget _community()=>ListView(padding:const EdgeInsets.all(18),children:[Row(children:[Expanded(child:_sectionTitle('المجتمع')),FilledButton.icon(onPressed:_addPost,icon:const Icon(Icons.add),label:const Text('منشور'))]),const Text('المنشورات محفوظة محليًا على جهازك، وليست منشورة لمستخدمين آخرين بعد.'),const SizedBox(height:12),if(posts.isEmpty)const _Empty('المجتمع هادئ الآن','أضف أول منشور تجريبي على جهازك.') else ...posts.map((p)=>_card('عضو GAMOVEX',p,''))]);
  Widget _vpn()=>ListView(padding:const EdgeInsets.all(18),children:[
    _sectionTitle('مركز VPN'),
    const Text('اختار جهازك وافتح التطبيق أو صفحة التنزيل الرسمية. الاتصال وإدارته يتمان داخل تطبيق مزوّد الخدمة، وليس من داخل GAMOVEX.'),
    const SizedBox(height:18),
    _vpnCard('VPN للموبايل','Android','تطبيقات رسمية للموبايل؛ ثبّت التطبيق من المتجر الرسمي وراجع إعدادات الخصوصية قبل الاستخدام.',[
      ('Cloudflare WARP — Google Play','https://play.google.com/store/apps/details?id=com.cloudflare.onedotonedotonedotone'),
      ('Proton VPN — Google Play','https://play.google.com/store/apps/details?id=ch.protonvpn.android'),
    ]),
    const SizedBox(height:14),
    _vpnCard('VPN للكمبيوتر','Windows','افتح صفحة الشركة الرسمية على الكمبيوتر ونزّل إصدار Windows المناسب لجهازك.',[
      ('Cloudflare WARP — دليل Windows','https://developers.cloudflare.com/warp-client/get-started/windows/'),
      ('Proton VPN — التنزيل الرسمي','https://protonvpn.com/download'),
    ]),
    const SizedBox(height:14),
    Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(16)),child:const Text('تنبيه: GAMOVEX لا يشغّل نفق VPN بنفسه ولا يملك خوادم VPN. لا تشارك كلمة المرور أو رموز الدخول مع أي شخص، وVPN لا يضمن تجاوز قيود الألعاب أو تحسين الـPing.',style:TextStyle(color:Colors.white70))),
  ]);
  Widget _settings()=>ListView(padding:const EdgeInsets.all(18),children:[
    _sectionTitle('الإعدادات'),
    Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(18)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Row(children:[Icon(Icons.person_outline,color:cyan),SizedBox(width:10),Text('الحساب',style:TextStyle(fontWeight:FontWeight.bold,fontSize:17))]),
      const SizedBox(height:8),const Text('تسجيل الدخول والمزامنة السحابية غير مفعّلين في هذه النسخة.',style:TextStyle(color:Colors.white70)),
      const Divider(height:24),
      const Row(children:[Icon(Icons.language,color:cyan),SizedBox(width:10),Text('اللغة',style:TextStyle(fontWeight:FontWeight.bold))]),
      const SizedBox(height:8),const Text('العربية — واجهة RTL',style:TextStyle(color:Colors.white70)),
      const Divider(height:24),
      const Row(children:[Icon(Icons.notifications_none,color:cyan),SizedBox(width:10),Text('الإشعارات',style:TextStyle(fontWeight:FontWeight.bold))]),
      const SizedBox(height:8),const Text('إشعارات الجهاز غير مفعّلة بعد.',style:TextStyle(color:Colors.white70)),
    ])),
    const SizedBox(height:16),
    Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(18),border:Border.all(color:purple.withValues(alpha:.25))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Row(children:[Icon(Icons.confirmation_number_outlined,color:cyan),SizedBox(width:10),Expanded(child:Text('الأكواد',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18))),]),
      const SizedBox(height:8),const Text('أضف أكوادك واحتفظ بها في سجل داخل التطبيق. التحقق من صلاحية أكواد العروض وتفعيل المزايا يحتاج خادم تفعيل رسمي، وهو غير مربوط في النسخة الحالية.',style:TextStyle(color:Colors.white70)),
      const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:_addCode,icon:const Icon(Icons.add),label:const Text('إضافة كود'))),
      const SizedBox(height:12),
      if(savedCodes.isEmpty) const _Empty('لا توجد أكواد محفوظة','الأكواد التي تضيفها ستظهر هنا على هذا الجهاز.') else ...savedCodes.map((c)=>Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:bg,borderRadius:BorderRadius.circular(12)),child:Row(children:[const Icon(Icons.key,color:cyan),const SizedBox(width:10),Expanded(child:SelectableText(c,style:const TextStyle(fontWeight:FontWeight.bold))),IconButton(tooltip:'حذف',onPressed:(){setState(()=>savedCodes.remove(c));_save();},icon:const Icon(Icons.delete_outline,color:Colors.white60))]))),
      if(savedCodes.isNotEmpty)const Text('الحالة: محفوظ محليًا فقط — لم يتم التحقق من الصلاحية أو التفعيل.',style:TextStyle(color:Colors.amberAccent,fontSize:12)),
    ])),
    const SizedBox(height:16),
    _tile('الدعم الفني','التواصل عبر واتساب',Icons.support_agent,()=>setState(()=>tab=6)),
    const SizedBox(height:12),
    const Center(child:Text('GAMOVEX Android 1.0.2 (Build 3)',style:TextStyle(color:Colors.white54))),
  ]);
  void _addCode(){final c=TextEditingController();showDialog(context:context,builder:(_)=>AlertDialog(backgroundColor:panel,title:const Text('إضافة كود'),content:TextField(controller:c,textCapitalization:TextCapitalization.characters,autocorrect:false,decoration:const InputDecoration(labelText:'اكتب الكود',hintText:'GAMOVEX-XXXX')),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('إلغاء')),FilledButton(onPressed:(){final code=c.text.trim().toUpperCase();if(code.isEmpty)return;if(savedCodes.contains(code)){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('هذا الكود محفوظ بالفعل.')));return;}setState(()=>savedCodes.insert(0,code));_save();Navigator.pop(context);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم حفظ الكود على هذا الجهاز. لم يتم التحقق من صلاحيته.')));},child:const Text('حفظ الكود'))]));}

  Widget _support()=>ListView(padding:const EdgeInsets.all(18),children:[
    _sectionTitle('الدعم الفني'),
    Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(20),border:Border.all(color:purple.withValues(alpha:.28))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Row(children:[Icon(Icons.support_agent,color:cyan,size:30),SizedBox(width:10),Expanded(child:Text('فريق دعم GAMOVEX',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)))]),
      const SizedBox(height:10),
      const Text('للمساعدة أو الإبلاغ عن مشكلة، تواصل معنا عبر واتساب. سيتم فتح محادثة مباشرة مع رقم الدعم.',style:TextStyle(color:Colors.white70)),
      const SizedBox(height:16),
      SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>_open(supportWhatsApp),icon:const Icon(Icons.chat),label:const Text('تواصل معنا عبر واتساب'))),
      const SizedBox(height:8),
      const SelectableText('01201783206',style:TextStyle(color:cyan,fontSize:17,fontWeight:FontWeight.bold)),
    ])),
    const SizedBox(height:16),
    Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(18)),child:const Row(children:[Icon(Icons.info_outline,color:cyan),SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('إصدار التطبيق',style:TextStyle(fontWeight:FontWeight.bold)),SizedBox(height:4),Text('GAMOVEX Android 1.0.2',style:TextStyle(color:Colors.white70))]))])),
    const SizedBox(height:12),
    const Text('ملاحظة: قد تحتاج إلى تثبيت واتساب واتصال بالإنترنت لفتح المحادثة.',style:TextStyle(color:Colors.white54,fontSize:12)),
  ]);
  Widget _vpnCard(String title,String platform,String detail,List<(String,String)> links)=>Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(18),border:Border.all(color:purple.withValues(alpha:.22))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[const Icon(Icons.shield_outlined,color:cyan,size:28),const SizedBox(width:9),Expanded(child:Text(title,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold))),Text(platform,style:const TextStyle(color:cyan))]),const SizedBox(height:8),Text(detail,style:const TextStyle(color:Colors.white70)),const SizedBox(height:12),...links.map((entry)=>Padding(padding:const EdgeInsets.only(top:7),child:OutlinedButton.icon(onPressed:()=>_open(entry.$2),icon:const Icon(Icons.open_in_new),label:Text(entry.$1),style:OutlinedButton.styleFrom(minimumSize:const Size.fromHeight(44)))))]));
  Widget _tile(String title,String sub,IconData icon,VoidCallback action)=>InkWell(onTap:action,borderRadius:BorderRadius.circular(18),child:Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(18),border:Border.all(color:purple.withValues(alpha: .18))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,color:cyan,size:27),const SizedBox(height:9),Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:3),Text(sub,style:TextStyle(fontSize:11,color:Colors.white.withValues(alpha: .65)))])));
  Widget _card(String title,String desc,String price)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(16)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),if(price.isNotEmpty)Text('$price جنيه',style:const TextStyle(color:cyan)),if(desc.isNotEmpty)Padding(padding:const EdgeInsets.only(top:6),child:Text(desc))]));
  Widget _sectionTitle(String t)=>Padding(padding:const EdgeInsets.only(bottom:12),child:Text(t,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)));
  Future<void> _open(String u)async{final uri=Uri.parse(u);if(!await launchUrl(uri,mode:LaunchMode.externalApplication)&&mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر فتح الرابط. تحقق من اتصال الإنترنت.')));}
  void _youtube(String q){if(q.trim().isEmpty)return;_open('https://www.youtube.com/results?search_query=${Uri.encodeComponent(q)}');}
  void _emulator()=>showModalBottomSheet(context:context,backgroundColor:panel,builder:(_)=>Directionality(textDirection:TextDirection.rtl,child:Padding(padding:const EdgeInsets.all(20),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Text('مركز محاكي الكمبيوتر',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),const SizedBox(height:8),const Text('المحاكي الحقيقي يعمل على Windows وليس داخل هاتف Android. اختر مصدرًا رسميًا لتنزيله على الكمبيوتر.'),const SizedBox(height:12),FilledButton(onPressed:()=>_open('https://www.gameloop.com'),child:const Text('GameLoop')),OutlinedButton(onPressed:()=>_open('https://play.google.com/googleplaygames'),child:const Text('Google Play Games للكمبيوتر')),OutlinedButton(onPressed:()=>_open('https://www.bluestacks.com'),child:const Text('BlueStacks')),const Divider(),const Text('VPN: استخدم تطبيق VPN موثوقًا من مزوده الرسمي. لا يضمن VPN تجاوز قيود الألعاب أو أنظمة الحماية.')]))));
  void _showAbout()=>showAboutDialog(context:context,applicationName:'GAMOVEX',applicationVersion:appVersion,children:[const Text('منصة للألعاب والسوق والتعليم والمجتمع. بعض وظائف المشاركة والمزامنة تحتاج خادمًا مركزيًا.')]);
}
class _Empty extends StatelessWidget{final String title,sub;const _Empty(this.title,this.sub);@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(18)),child:Column(children:[const Icon(Icons.inbox_outlined,color:cyan,size:34),const SizedBox(height:8),Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),Text(sub,style:TextStyle(color:Colors.white.withValues(alpha: .6))) ]));}
