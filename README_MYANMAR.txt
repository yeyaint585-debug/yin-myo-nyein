ယဉ်မျိုးငြိမ်း — အွန်လိုင်း App စတင်ပရောဂျက်

ဒီ ZIP ထဲမှာ Flutter + Firebase အခြေခံကုဒ်၊ အကောင့်ဖွင့်စနစ်နဲ့
အွန်လိုင်းစာသားတင်/ဖတ်/Like လုပ်နိုင်တဲ့ ပထမအဆင့် ပါဝင်ပါတယ်။

အရေးကြီးချက်
- ဒီ ZIP တစ်ခုတည်းနဲ့ App က အွန်လိုင်းမှာ ချက်ချင်းအလုပ်မလုပ်သေးပါ။
- Firebase project တစ်ခု ဖန်တီးပြီး Android app ကို မှတ်ပုံတင်ရပါမယ်။
- Firebase Authentication မှာ Email/Password နဲ့ Phone ကို Enable လုပ်ရပါမယ်။
- Firestore Database ဖန်တီးပြီး firestore.rules ကို Rules နေရာမှာ ထည့်ရပါမယ်။
- Phone OTP အတွက် Firebase ဖုန်းအတည်ပြုမှု သတ်မှတ်ချက်များနှင့် SMS ဒေသဆိုင်ရာ ရရှိနိုင်မှုကို စစ်ဆေးပါ။
- Firebase အခကြေးငွေ/အသုံးပြုမှုကန့်သတ်ချက်များကို ထုတ်ဝေမီ စစ်ဆေးပါ။

စတင်ရန်
1. Flutter SDK နှင့် Android Studio တပ်ဆင်ပါ။
2. Terminal မှာ `flutter create yin_myo_nyein` လုပ်ပါ။
3. ဒီ ZIP ထဲက pubspec.yaml နှင့် lib/main.dart ကို project ထဲသို့ ကူးထည့်ပါ။
4. Firebase Console မှာ project ဖန်တီးပါ။
5. Firebase CLI နှင့် FlutterFire CLI တပ်ဆင်ပြီး
   `flutterfire configure` ကို run ပါ။ ထိုအခါ lib/firebase_options.dart ကို
   အလိုအလျောက် ဖန်တီးပေးပါမယ်။
6. Firebase Console > Authentication > Sign-in method မှာ
   Email/Password နှင့် Phone ကို ဖွင့်ပါ။
7. Firestore Database ဖန်တီးပြီး firestore.rules ကို Rules ထဲတွင် publish လုပ်ပါ။
8. `flutter pub get`
9. `flutter run`

ပါဝင်ပြီးသား
- အီးမေးလ်ဖြင့် အကောင့်ဖွင့်ခြင်းနှင့် ဝင်ခြင်း
- ဖုန်း OTP အတည်ပြုခြင်း
- Firestore မှ အွန်လိုင်းစာသား feed
- စာသားတင်ခြင်းနှင့် Like

မပြီးသေးသော အပိုင်း
- Chat / Private messages
- Comments နှင့် notifications
- Report / block / moderation
- Password reset UI နှင့် account deletion
- Privacy policy, terms, data deletion workflow
- Production security review, abuse prevention, backups
- App icon, signing, Play Store release

လုံခြုံရေး
- Firebase config file သည် project identifier များပါဝင်နိုင်သော်လည်း
  Security Rules မရှိဘဲ ဒေတာကို မကာကွယ်နိုင်ပါ။
- Service account private key သို့မဟုတ် admin credential ကို App ထဲ မထည့်ပါနှင့်။
- အများပြည်သူသို့ မဖြန့်ချိမီ Security Rules နှင့် OTP ကို စမ်းသပ်စစ်ဆေးပါ။
