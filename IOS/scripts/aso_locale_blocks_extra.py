"""Extra App Store ASO copy for SecretSnap — 28 additional locales.

Import into write_secretsnap_aso_metadata.py or sync scripts.
Capture-first messaging: in-app camera only, no Photos library import.
"""

from __future__ import annotations

WEBSITE = "https://secretsnap.lubanlock.app"
SUPPORT_BLOCK = f"""Website: {WEBSITE}
Privacy: {WEBSITE}/privacy
Terms: {WEBSITE}/terms
Support: {WEBSITE}/support"""

EXTRA_BLOCKS: dict[str, dict[str, str]] = {
    "hi": {
        "subtitle": "निजी एन्क्रिप्ट फोटो वॉल्ट",
        "promotional_text": "ऐप में फोटो और वीडियो कैप्चर करें — AES-256 स्थानीय एन्क्रिप्शन, बिना क्लाउड। SecretSnap Pro 7 दिन मुफ्त।",
        "description": f"""SecretSnap iPhone पर फोटो, वीडियो और ऑडियो के लिए निजी वॉल्ट है — ऐप में कैप्चर करके स्थानीय रूप से एन्क्रिप्ट। कोई खाता नहीं, कोई क्लाउड नहीं।

🔒 डिवाइस पर 100% गोपनीयता
• AES-256 एन्क्रिप्शन
• पूर्ण ऑफलाइन · Face ID / Touch ID
• सिस्टम Photos ऐप से अलग

📸 ऐप में कैप्चर
• कैमरा, वीडियो और वॉइस मेमो सीधे वॉल्ट में
• एल्बम, सॉर्टिंग, फ़िल्टर
• कैप्चर वैधता — समय पर ऑटो-डिलीट
• जरूरत पर ही एक्सपोर्ट

🛡 उन्नत सुरक्षा
• घुसपैठ अलर्ट — गलत पासवर्ड लॉग, फ्रंट कैमरा (वैकल्पिक)
• आपातकालीन लॉक — फोन उलटाकर तुरंत लॉक
• भ्रामक पासवर्ड (Pro) — दूसरा पासवर्ड, नकली वॉल्ट
• पासवर्ड पुनर्प्राप्ति — सुरक्षा प्रश्न

💾 एन्क्रिप्टेड बैकअप (Pro)

SecretSnap Pro: कैप्चर, बैकअप, भ्रामक पासवर्ड, अलर्ट

मुफ्त: वॉल्ट पासवर्ड, बायोमेट्रिक, पासवर्ड पुनर्प्राप्ति

साप्ताहिक · मासिक · वार्षिक (7 दिन मुफ्त) · आजीवन

{SUPPORT_BLOCK}""",
        "keywords": "निजी,फोटो,वॉल्ट,एन्क्रिप्ट,कैप्चर,ऑफलाइन,सुरक्षित,बैकअप,डिकॉय,faceid,गोपनीय",
    },
    "bn": {
        "subtitle": "ব্যক্তিগত এনক্রিপ্ট ভল্ট",
        "promotional_text": "অ্যাপে ছবি ও ভিডিও ক্যাপচার — AES-256 স্থানীয় এনক্রিপশন, ক্লাউড নেই। SecretSnap Pro ৭ দিন বিনামূল্যে।",
        "description": f"""SecretSnap iPhone-এ ছবি, ভিডিও ও অডিওর ব্যক্তিগত ভল্ট — অ্যাপে ক্যাপচার করে স্থানীয়ভাবে এনক্রিপ্ট। কোনো অ্যাকাউন্ট নেই, কোনো ক্লাউড নেই।

🔒 ডিভাইসে ১০০% গোপনীয়তা
• AES-256 এনক্রিপশন
• সম্পূর্ণ অফলাইন · Face ID / Touch ID
• সিস্টেম Photos থেকে আলাদা

📸 অ্যাপে ক্যাপচার
• ক্যামেরা, ভিডিও ও ভয়েস মেমো সরাসরি ভল্টে
• অ্যালবাম, সাজানো, ফিল্টার
• ক্যাপচার মেয়াদ — স্বয়ং মুছে ফেলা
• প্রয়োজনে এক্সপোর্ট

🛡 উন্নত নিরাপত্তা
• অনুপ্রবেশ সতর্কতা — ভুল পাসওয়ার্ড লগ, সামনের ক্যামেরা (ঐচ্ছিক)
• জরুরি লক — ফোন উল্টে তৎক্ষণাৎ লক
• প্রতারণা পাসওয়ার্ড (Pro) — আলাদা নকল ভল্ট
• পাসওয়ার্ড পুনরুদ্ধার — নিরাপত্তা প্রশ্ন

💾 এনক্রিপ্টেড ব্যাকআপ (Pro)

SecretSnap Pro: ক্যাপচার, ব্যাকআপ, প্রতারণা পাসওয়ার্ড, সতর্কতা

বিনামূল্যে: ভল্ট পাসওয়ার্ড, বায়োমেট্রিক, পাসওয়ার্ড পুনরুদ্ধার

সাপ্তাহিক · মাসিক · বার্ষিক (৭ দিন বিনামূল্যে) · আজীবন

{SUPPORT_BLOCK}""",
        "keywords": "ব্যক্তিগত,ছবি,ভল্ট,এনক্রিপ্ট,ক্যাপচার,অফলাইন,নিরাপদ,ব্যাকআপ,প্রতারণা,faceid",
    },
    "pa": {
        "subtitle": "ਨਿੱਜੀ ਐਨਕ੍ਰਿਪਟ ਫੋਟੋ ਵਾਲਟ",
        "promotional_text": "ਐਪ ਵਿੱਚ ਫੋਟੋ ਤੇ ਵੀਡੀਓ ਕੈਪਚਰ — AES-256 ਲੋਕਲ ਐਨਕ੍ਰਿਪਸ਼ਨ, ਕਲਾਊਡ ਨਹੀਂ। SecretSnap Pro 7 ਦਿਨ ਮੁਫ਼ਤ।",
        "description": f"""SecretSnap iPhone ਲਈ ਨਿੱਜੀ ਵਾਲਟ ਹੈ — ਫੋਟੋ, ਵੀਡੀਓ ਅਤੇ ਆਡੀਓ ਐਪ ਵਿੱਚ ਕੈਪਚਰ ਕਰਕੇ ਲੋਕਲ ਐਨਕ੍ਰਿਪਟ। ਕੋਈ ਖਾਤਾ ਨਹੀਂ, ਕੋਈ ਕਲਾਊਡ ਨਹੀਂ।

🔒 ਡਿਵਾਈਸ 'ਤੇ 100% ਪਰਦੇਦਾਰੀ
• AES-256 ਐਨਕ੍ਰਿਪਸ਼ਨ
• ਪੂਰੀ ਤਰ੍ਹਾਂ ਔਫਲਾਈਨ · Face ID / Touch ID
• ਸਿਸਟਮ Photos ਤੋਂ ਅਲੱਗ

📸 ਐਪ ਵਿੱਚ ਕੈਪਚਰ
• ਕੈਮਰਾ, ਵੀਡੀਓ ਅਤੇ ਵੌਇਸ ਮੇਮੋ ਸਿੱਧੇ ਵਾਲਟ ਵਿੱਚ
• ਐਲਬਮ, ਸੌਰਟਿੰਗ, ਫਿਲਟਰ
• ਕੈਪਚਰ ਵੈਧਤਾ — ਆਟੋ-ਮਿਟਾਓ
• ਲੋੜ ਪੈਣ 'ਤੇ ਐਕਸਪੋਰਟ

🛡 ਉੱਨਤ ਸੁਰੱਖਿਆ
• ਘੁਸਪੈਠ ਅਲਰਟ — ਗਲਤ ਪਾਸਵਰਡ ਲਾਗ, ਫਰੰਟ ਕੈਮਰਾ (ਵਿਕਲਪਿਕ)
• ਐਮਰਜੈਂਸੀ ਲਾਕ — ਫੋਨ ਉਲਟਾ ਕੇ ਤੁਰੰਤ ਲਾਕ
• ਧੋਖਾ ਪਾਸਵਰਡ (Pro) — ਵੱਖਰਾ ਨਕਲੀ ਵਾਲਟ
• ਪਾਸਵਰਡ ਰਿਕਵਰੀ — ਸੁਰੱਖਿਆ ਸਵਾਲ

💾 ਐਨਕ੍ਰਿਪਟ ਬੈਕਅੱਪ (Pro)

SecretSnap Pro: ਕੈਪਚਰ, ਬੈਕਅੱਪ, ਧੋਖਾ ਪਾਸਵਰਡ, ਅਲਰਟ

ਮੁਫ਼ਤ: ਵਾਲਟ ਪਾਸਵਰਡ, ਬਾਇਓਮੈਟ੍ਰਿਕ, ਪਾਸਵਰਡ ਰਿਕਵਰੀ

ਹਫ਼ਤਾਵਾਰ · ਮਹੀਨਾਵਾਰ · ਸਾਲਾਨਾ (7 ਦਿਨ ਮੁਫ਼ਤ) · ਜੀਵਨ ਭਰ

{SUPPORT_BLOCK}""",
        "keywords": "ਨਿੱਜੀ,ਫੋਟੋ,ਵਾਲਟ,ਐਨਕ੍ਰਿਪਟ,ਕੈਪਚਰ,ਔਫਲਾਈਨ,ਸੁਰੱਖਿਅਤ,ਬੈਕਅੱਪ,ਧੋਖਾ,faceid",
    },
    "mr": {
        "subtitle": "खाजगी एन्क्रिप्ट फोटो व्हॉल्ट",
        "promotional_text": "अॅपमध्ये फोटो आणि व्हिडिओ कॅप्चर — AES-256 स्थानिक एन्क्रिप्शन, क्लाउड नाही. SecretSnap Pro 7 दिवस मोफत.",
        "description": f"""SecretSnap iPhone वर फोटो, व्हिडिओ आणि ऑडिओसाठी खाजगी व्हॉल्ट — अॅपमध्ये कॅप्चर करून स्थानिक एन्क्रिप्ट. खाते नाही, क्लाउड नाही.

🔒 डिव्हाइसवर 100% गोपनीयता
• AES-256 एन्क्रिप्शन
• पूर्ण ऑफलाइन · Face ID / Touch ID
• सिस्टम Photos पासून वेगळे

📸 अॅपमध्ये कॅप्चर
• कॅमेरा, व्हिडिओ आणि व्हॉइस मेमो थेट व्हॉल्टमध्ये
• अल्बम, सॉर्टिंग, फिल्टर
• कॅप्चर वैधता — ऑटो-डिलीट
• गरज असल्यास एक्सपोर्ट

🛡 प्रगत सुरक्षा
• घुसकाव अलर्ट — चुकीचा पासवर्ड लॉग, समोरी कॅमेरा (पर्यायी)
• आणीबंदी लॉक — फोन उलटून त्वरित लॉक
• फसवणूक पासवर्ड (Pro) — वेगळा नकली व्हॉल्ट
• पासवर्ड पुनर्प्राप्ती — सुरक्षा प्रश्न

💾 एन्क्रिप्टेड बॅकअप (Pro)

SecretSnap Pro: कॅप्चर, बॅकअप, फसवणूक पासवर्ड, अलर्ट

मोफत: व्हॉल्ट पासवर्ड, बायोमेट्रिक, पासवर्ड पुनर्प्राप्ती

साप्ताहिक · मासिक · वार्षिक (7 दिवस मोफत) · आजीवन

{SUPPORT_BLOCK}""",
        "keywords": "खाजगी,फोटो,व्हॉल्ट,एन्क्रिप्ट,कॅप्चर,ऑफलाइन,सुरक्षित,बॅकअप,फसवणूक,faceid",
    },
    "ml": {
        "subtitle": "സ്വകാര്യ എൻക്രിപ്റ്റ് വോൾട്ട്",
        "promotional_text": "ആപ്പിൽ ഫോട്ടോ & വീഡിയോ കാപ്ചർ — AES-256 ലോക്കൽ എൻക്രിപ്ഷൻ, ക്ലൗഡ് ഇല്ല. SecretSnap Pro 7 ദിവസം സൗജന്യം.",
        "description": f"""SecretSnap iPhone-ൽ ഫോട്ടോ, വീഡിയോ, ഓഡിയോയ്‌ക്കുള്ള സ്വകാര്യ വോൾട്ട് — ആപ്പിൽ കാപ്ചർ ചെയ്ത് പ്രാദേശികമായി എൻക്രിപ്റ്റ്. അക്കൗണ്ട് ഇല്ല, ക്ലൗഡ് ഇല്ല.

🔒 100% ഡിവൈസ് പ്രൈവസി
• AES-256 എൻക്രിപ്ഷൻ
• പൂർണ്ണ ഓഫ്‌ലൈൻ · Face ID / Touch ID
• സിസ്റ്റം Photos-ൽ നിന്ന് വേർതിരിച്ച്

📸 ആപ്പിൽ കാപ്ചർ
• ക്യാമറ, വീഡിയോ, വോയിസ് മെമോ നേരിട്ട് വോൾട്ടിൽ
• ആൽബം, സോർട്ടിംഗ്, ഫിൽട്ടർ
• കാപ്ചർ കാലാവധി — ഓട്ടോ-ഡിലീറ്റ്
• ആവശ്യമുള്ളപ്പോൾ എക്സ്‌പോർട്ട്

🛡 വിപുലമായ സുരക്ഷ
• കടന്നുകയറ്റ അലർട്ട് — തെറ്റായ പാസ്‌വേഡ് ലോഗ്, ഫ്രണ്ട് കാമറ (ഓപ്ഷണൽ)
• അടിയന്തര ലോക്ക് — ഫോൺ തിരിച്ച് ഉടൻ ലോക്ക്
• വഞ്ചന പാസ്‌വേഡ് (Pro) — വേറിട്ട നകലി വോൾട്ട്
• പാസ്‌വേഡ് വീണ്ടെടുക്കൽ — സുരക്ഷാ ചോദ്യം

💾 എൻക്രിപ്റ്റ് ബാക്കപ്പ് (Pro)

SecretSnap Pro: കാപ്ചർ, ബാക്കപ്പ്, വഞ്ചന പാസ്‌വേഡ്, അലർട്ടുകൾ

സൗജന്യം: വോൾട്ട് പാസ്‌വേഡ്, ബയോമെട്രിക്, പാസ്‌വേഡ് വീണ്ടെടുക്കൽ

പ്രതിവാര · പ്രതിമാസ · വാർഷിക (7 ദിവസം സൗജന്യം) · ആജീവനാന്തം

{SUPPORT_BLOCK}""",
        "keywords": "സ്വകാര്യ,ഫോട്ടോ,വോൾട്ട്,എൻക്രിപ്റ്റ്,കാപ്ചർ,ഓഫ്‌ലൈൻ,സുരക്ഷിത,ബാക്കപ്പ്,വഞ്ചന,faceid",
    },
    "ta": {
        "subtitle": "தனியார் குறியாக்க பெட்டகம்",
        "promotional_text": "ஆப்பில் புகைப்படம் & வீடியோ பிடிக்கவும் — AES-256 உள்ளூர் குறியாக்கம், க்ளவுட் இல்லை. SecretSnap Pro 7 நாள் இலவசம்.",
        "description": f"""SecretSnap iPhone-ல் புகைப்படம், வீடியோ, ஆடியோவுக்கான தனியார் பெட்டகம் — ஆப்பில் பிடித்து உள்ளூரில் குறியாக்கம். கணக்கு இல்லை, க்ளவுட் இல்லை.

🔒 100% சாதனத்தில் தனியுரிமை
• AES-256 குறியாக்கம்
• முழு ஆஃப்லைன் · Face ID / Touch ID
• சிஸ்டம் Photos-லிருந்து தனி

📸 ஆப்பில் பிடிப்பு
• கேமரா, வீடியோ, குரல் மெமோ நேரடி பெட்டகம்
• ஆல்பம், வரிசை, வடிகட்டி
• பிடிப்பு காலாவதி — தானாக நீக்கம்
• தேவையானபோது ஏற்றுமதி

🛡 மேம்பட்ட பாதுகாப்பு
• ஊடுருவல் எச்சரிக்கை — தவறான கடவுச்சொல் பதிவு, முன் கேமரா (விருப்பம்)
• அவசர பூட்டு — தொலைபேசி தலைகீழாக பூட்டு
• மயக்க கடவுச்சொல் (Pro) — தனி போலி பெட்டகம்
• கடவுச்சொல் மீட்பு — பாதுகாப்பு கேள்வி

💾 குறியாக்க பேக்அப் (Pro)

SecretSnap Pro: பிடிப்பு, பேக்அப், மயக்க கடவுச்சொல், எச்சரிக்கைகள்

இலவசம்: பெட்டக கடவுச்சொல், Face ID / Touch ID, கடவுச்சொல் மீட்பு

வார · மாத · ஆண்டு (7 நாள் இலவசம்) · வாழ்நாள்

{SUPPORT_BLOCK}""",
        "keywords": "தனியார்,புகைப்படம்,பெட்டகம்,குறியாக்கம்,பிடிப்பு,ஆஃப்லைன்,பாதுகாப்பு,பேக்அப்,மயக்கம்,faceid",
    },
    "te": {
        "subtitle": "ప్రైవేట్ ఎన్‌క్రిప్ట్ వాల్ట్",
        "promotional_text": "యాప్‌లో ఫోటో & వీడియో క్యాప్చర్ — AES-256 లోకల్ ఎన్‌క్రిప్షన్, క్లౌడ్ లేదు. SecretSnap Pro 7 రోజులు ఉచితం.",
        "description": f"""SecretSnap iPhone కోసం ప్రైవేట్ వాల్ట్ — ఫోటో, వీడియో, ఆడియో యాప్‌లో క్యాప్చర్ చేసి లోకల్‌గా ఎన్‌క్రిప్ట్. అకౌంట్ లేదు, క్లౌడ్ లేదు.

🔒 100% డివైస్‌లో గోప్యత
• AES-256 ఎన్‌క్రిప్షన్
• పూర్తి ఆఫ్‌లైన్ · Face ID / Touch ID
• సిస్టమ్ Photos నుండి వేరు

📸 యాప్‌లో క్యాప్చర్
• కెమెరా, వీడియో, వాయిస్ మెమో నేరుగా వాల్ట్‌లో
• ఆల్బమ్, సార్టింగ్, ఫిల్టర్
• క్యాప్చర్ వ్యవధి — ఆటో-డిలీట్
• అవసరమైనప్పుడు ఎగుమతి

🛡 అధునాతన భద్రత
• చొరబాటు హెచ్చరిక — తప్పు పాస్‌వర్డ్ లాగ్, ముందు కెమెరా (ఐచ్ఛికం)
• అత్యవసర లాక్ — ఫోన్ తిప్పి వెంటనే లాక్
• మోస పాస్‌వర్డ్ (Pro) — వేరైన నకిలీ వాల్ట్
• పాస్‌వర్డ్ పునరుద్ధరణ — భద్రతా ప్రశ్న

💾 ఎన్‌క్రిప్ట్ బ్యాకప్ (Pro)

SecretSnap Pro: క్యాప్చర్, బ్యాకప్, మోస పాస్‌వర్డ్, హెచ్చరికలు

ఉచితం: వాల్ట్ పాస్‌వర్డ్, బయోమెట్రిక్, పాస్‌వర్డ్ పునరుద్ధరణ

వార · నెల · సంవత్సర (7 రోజులు ఉచితం) · జీవితకాల

{SUPPORT_BLOCK}""",
        "keywords": "ప్రైవేట్,ఫోటో,వాల్ట్,ఎన్‌క్రిప్ట్,క్యాప్చర్,ఆఫ్‌లైన్,సురక్షిత,బ్యాకప్,మోసం,faceid",
    },
    "kn": {
        "subtitle": "ಖಾಸಗಿ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಫೋಟೋ ವಾಲ್ಟ್",
        "promotional_text": "ಆ್ಯಪ್‌ನಲ್ಲಿ ಫೋಟೋ ಮತ್ತು ವೀಡಿಯೋ ಕ್ಯಾಪ್ಚರ್ — AES-256 ಸ್ಥಳೀಯ ಎನ್‌ಕ್ರಿಪ್ಷನ್, ಕ್ಲೌಡ್ ಇಲ್ಲ. SecretSnap Pro 7 ದಿನಗಳು ಉಚಿತ.",
        "description": f"""SecretSnap iPhone ಗಾಗಿ ಖಾಸಗಿ ವಾಲ್ಟ್ — ಫೋಟೋ, ವೀಡಿಯೋ, ಆಡಿಯೋ ಆ್ಯಪ್‌ನಲ್ಲಿ ಕ್ಯಾಪ್ಚರ್ ಮಾಡಿ ಸ್ಥಳೀಯವಾಗಿ ಎನ್‌ಕ್ರಿಪ್ಟ್. ಖಾತೆ ಇಲ್ಲ, ಕ್ಲೌಡ್ ಇಲ್ಲ.

🔒 100% ಸಾಧನದಲ್ಲಿ ಗೌಪ್ಯತೆ
• AES-256 ಎನ್‌ಕ್ರಿಪ್ಷನ್
• ಸಂಪೂರ್ಣ ಆಫ್‌ಲೈನ್ · Face ID / Touch ID
• ಸಿಸ್ಟಮ್ Photos ನಿಂದ ಪ್ರತ್ಯೇಕ

📸 ಆ್ಯಪ್‌ನಲ್ಲಿ ಕ್ಯಾಪ್ಚರ್
• ಕ್ಯಾಮರಾ, ವೀಡಿಯೋ, ವಾಯ್ಸ್ ಮೆಮೊ ನೇರವಾಗಿ ವಾಲ್ಟ್‌ಗೆ
• ಆಲ್ಬಮ್, ಸಾರ್ಟಿಂಗ್, ಫಿಲ್ಟರ್
• ಕ್ಯಾಪ್ಚರ್ ಅವಧಿ — ಆಟೋ-ಡಿಲೀಟ್
• ಅಗತ್ಯವಿದ್ದಾಗ ಎಕ್ಸ್‌ಪೋರ್ಟ್

🛡 ಸುಧಾರಿತ ಭದ್ರತೆ
• ನುಗ್ಗುವಿಕೆ ಎಚ್ಚರಿಕೆ — ತಪ್ಪು ಪಾಸ್‌ವರ್ಡ್ ಲಾಗ್, ಮುಂಭಾಗ ಕ್ಯಾಮರಾ (ಐಚ್ಛಿಕ)
• ತುರ್ತು ಲಾಕ್ — ಫೋನ್ ತಿರುಗಿಸಿ ತಕ್ಷಣ ಲಾಕ್
• ಮೋಸ ಪಾಸ್‌ವರ್ಡ್ (Pro) — ಪ್ರತ್ಯೇಕ ನಕಲಿ ವಾಲ್ಟ್
• ಪಾಸ್‌ವರ್ಡ್ ಮರುಪಡೆಯುವಿಕೆ — ಭದ್ರತಾ ಪ್ರಶ್ನೆ

💾 ಎನ್‌ಕ್ರಿಪ್ಟ್ ಬ್ಯಾಕಪ್ (Pro)

SecretSnap Pro: ಕ್ಯಾಪ್ಚರ್, ಬ್ಯಾಕಪ್, ಮೋಸ ಪಾಸ್‌ವರ್ಡ್, ಎಚ್ಚರಿಕೆಗಳು

ಉಚಿತ: ವಾಲ್ಟ್ ಪಾಸ್‌ವರ್ಡ್, ಬಯೋಮೆಟ್ರಿಕ್, ಪಾಸ್‌ವರ್ಡ್ ಮರುಪಡೆಯುವಿಕೆ

ವಾರ · ತಿಂಗಳ · ವಾರ್ಷಿಕ (7 ದಿನಗಳು ಉಚಿತ) · ಜೀವಿತಾವಧಿ

{SUPPORT_BLOCK}""",
        "keywords": "ಖಾಸಗಿ,ಫೋಟೋ,ವಾಲ್ಟ್,ಎನ್‌ಕ್ರಿಪ್ಟ್,ಕ್ಯಾಪ್ಚರ್,ಆಫ್‌ಲೈನ್,ಸುರಕ್ಷಿತ,ಬ್ಯಾಕಪ್,ಮೋಸ,faceid",
    },
    "gu": {
        "subtitle": "ખાનગી એન્ક્રિપ્ટ ફોટો વૉલ્ટ",
        "promotional_text": "એપમાં ફોટો અને વીડિયો કેપ્ચર — AES-256 લોકલ એન્ક્રિપ્શન, ક્લાઉડ નહીં. SecretSnap Pro 7 દિવસ મફત.",
        "description": f"""SecretSnap iPhone માટે ખાનગી વૉલ્ટ — ફોટો, વીડિયો અને ઑડિયો એપમાં કેપ્ચર કરીને લોકલ એન્ક્રિપ્ટ. એકાઉન્ટ નહીં, ક્લાઉડ નહીં.

🔒 100% ડિવાઇસ પર ગોપનીયતા
• AES-256 એન્ક્રિપ્શન
• સંપૂર્ણ ઑફલાઇન · Face ID / Touch ID
• સિસ્ટમ Photos થી અલગ

📸 એપમાં કેપ્ચર
• કેમેરા, વીડિયો અને વૉઇસ મેમો સીધા વૉલ્ટમાં
• આલ્બમ, સૉર્ટિંગ, ફિલ્ટર
• કેપ્ચર વૈધતા — ઑટો-ડિલીટ
• જરૂર પડે ત્યારે એક્સપોર્ટ

🛡 અદ્યતન સુરક્ષા
• ઘુસણખોરી ચેતવણી — ખોટો પાસવર્ડ લોગ, ફ્રન્ટ કેમેરા (વૈકલ્પિક)
• કટોકટી લૉક — ફોન ઊંધો કરી તરત લૉક
• ધોકાદાયી પાસવર્ડ (Pro) — અલગ નકલી વૉલ્ટ
• પાસવર્ડ પુનઃપ્રાપ્તિ — સુરક્ષા પ્રશ્ન

💾 એન્ક્રિપ્ટ બેકઅપ (Pro)

SecretSnap Pro: કેપ્ચર, બેકઅપ, ધોકાદાયી પાસવર્ડ, ચેતવણીઓ

મફત: વૉલ્ટ પાસવર્ડ, બાયોમેટ્રિક, પાસવર્ડ પુનઃપ્રાપ્તિ

સાપ્તાહિક · માસિક · વાર્ષિક (7 દિવસ મફત) · આજીવન

{SUPPORT_BLOCK}""",
        "keywords": "ખાનગી,ફોટો,વૉલ્ટ,એન્ક્રિપ્ટ,કેપ્ચર,ઑફલાઇન,સુરક્ષિત,બેકઅપ,ધોકો,faceid",
    },
    "or": {
        "subtitle": "ବ୍ୟକ୍ତିଗତ ଏନକ୍ରିପ୍ଟ ଭଲ୍ଟ",
        "promotional_text": "ଆପ୍‌ରେ ଫଟୋ ଓ ଭିଡିଓ କ୍ୟାପଚର — AES-256 ସ୍ଥାନୀୟ ଏନକ୍ରିପ୍ସନ, କ୍ଲାଉଡ୍ ନାହିଁ। SecretSnap Pro 7 ଦିନ ମାଗଣା।",
        "description": f"""SecretSnap iPhone ପାଇଁ ବ୍ୟକ୍ତିଗତ ଭଲ୍ଟ — ଫଟୋ, ଭିଡିଓ, ଅଡିଓ ଆପ୍‌ରେ କ୍ୟାପଚର କରି ସ୍ଥାନୀୟ ଏନକ୍ରିପ୍ଟ। ଆକାଉଣ୍ଟ ନାହିଁ, କ୍ଲାଉଡ୍ ନାହିଁ।

🔒 100% ଡିଭାଇସ୍‌ରେ ଗୋପନୀୟତା
• AES-256 ଏନକ୍ରିପ୍ସନ
• ସମ୍ପୂର୍ଣ୍ଣ ଅଫଲାଇନ · Face ID / Touch ID
• ସିଷ୍ଟମ Photos ଠାରୁ ଅଲଗା

📸 ଆପ୍‌ରେ କ୍ୟାପଚର
• କ୍ୟାମେରା, ଭିଡିଓ, ଭଏସ୍ ମେମୋ ସିଧା ଭଲ୍ଟରେ
• ଆଲବମ, ସର୍ଟିଂ, ଫିଲ୍ଟର
• କ୍ୟାପଚର ମেয়াদ — ଅଟୋ-ଡିଲିଟ୍
• ଆବଶ୍ୟକ ହେଲେ ଏକ୍ସପୋର୍ଟ

🛡 ଉନ୍ନତ ସୁରକ୍ଷା
• ଅନୁପ୍ରବେଶ ସତର୍କତା — ଭୁଲ ପାସୱାର୍ଡ ଲଗ୍, ସାମ୍ନା କ୍ୟାମେରା (ବିକଳ୍ପ)
• ଜରୁରୀ ଲକ୍ — ଫୋନ୍ ଉଲଟାଇ ତୁରନ୍ତ ଲକ୍
• ପ୍ରତାରଣା ପାସୱାର୍ଡ (Pro) — ଅଲଗା ନକଲି ଭଲ୍ଟ
• ପାସୱାର୍ଡ ପୁନରୁଦ୍ଧାର — ସୁରକ୍ଷା ପ୍ରଶ୍ନ

💾 ଏନକ୍ରିପ୍ଟ ବ୍ୟାକଅପ୍ (Pro)

SecretSnap Pro: କ୍ୟାପଚର, ବ୍ୟାକଅପ୍, ପ୍ରତାରଣା ପାସୱାର୍ଡ, ସତର୍କତା

ମାଗଣା: ଭଲ୍ଟ ପାସୱାର୍ଡ, ବାୟୋମେଟ୍ରିକ୍, ପାସୱାର୍ଡ ପୁନରୁଦ୍ଧାର

ସାପ୍ତାହିକ · ମାସିକ · ବାର୍ଷିକ (7 ଦିନ ମାଗଣା) · ଆଜୀବନ

{SUPPORT_BLOCK}""",
        "keywords": "ବ୍ୟକ୍ତିଗତ,ଫଟୋ,ଭଲ୍ଟ,ଏନକ୍ରିପ୍ଟ,କ୍ୟାପଚର,ଅଫଲାଇନ,ସୁରକ୍ଷିତ,ବ୍ୟାକଅପ୍,ପ୍ରତାରଣା,faceid",
    },
    "pl": {
        "subtitle": "Prywatny szyfrowany sejf",
        "promotional_text": "Rób zdjęcia i filmy w aplikacji — AES-256 lokalnie, bez chmury. Wypróbuj SecretSnap Pro przez 7 dni za darmo.",
        "description": f"""SecretSnap to prywatny sejf na zdjęcia, filmy i audio — nagrywane w aplikacji i szyfrowane lokalnie na iPhone. Bez konta, bez chmury.

🔒 PRYWATNOŚĆ NA URZĄDZENIU
• Szyfrowanie AES-256
• W pełni offline · Face ID / Touch ID
• Oddzielnie od systemowych Zdjęć

📸 NAGRYWANIE W APLIKACJI
• Aparat, wideo i notatki głosowe prosto do sejfu
• Albumy, sortowanie, filtry
• Ważność nagrania z auto-usuwaniem
• Eksport tylko gdy chcesz

🛡 BEZPIECZEŃSTWO
• Alert włamania · Blokada awaryjna
• Hasło-przynęta (Pro) · Odzyskiwanie hasła

💾 Szyfrowana kopia (Pro)

SecretSnap Pro: nagrywanie, backup, przynęta, alerty

Bezpłatnie: hasło sejfu, biometria, odzyskiwanie

Tygodniowy · Miesięczny · Roczny (7 dni gratis) · Dożywotni

{SUPPORT_BLOCK}""",
        "keywords": "prywatny,zdjęcie,sejf,szyfrowanie,nagrywanie,offline,bezpieczny,backup,przynęta,faceid",
    },
    "nl": {
        "subtitle": "Privé versleutelde fotokluis",
        "promotional_text": "Maak foto's en video's in de app — AES-256 lokaal, geen cloud. Probeer SecretSnap Pro 7 dagen gratis.",
        "description": f"""SecretSnap is een privékluis voor foto's, video's en audio — vastgelegd in de app en lokaal versleuteld op je iPhone. Geen account, geen cloud.

🔒 100% LOKAAL
• AES-256-versleuteling
• Volledig offline · Face ID / Touch ID
• Gescheiden van systeem Foto's

📸 VASTLEGGEN IN DE APP
• Camera, video en spraakmemo's direct in de kluis
• Albums, sorteren, filters
• Vastleggeldheid met auto-verwijderen
• Exporteren wanneer jij wilt

🛡 BEVEILIGING
• Inbraakalarm · Noodvergrendeling
• Lokwachtwoord (Pro) · Wachtwoordherstel

💾 Versleutelde backup (Pro)

SecretSnap Pro: vastleggen, backup, lok, alarmen

Gratis: kluiswachtwoord, biometrie, herstel

Wekelijks · Maandelijks · Jaarlijks (7 dagen gratis) · Levenslang

{SUPPORT_BLOCK}""",
        "keywords": "privé,foto,kluis,versleutelen,vastleggen,offline,veilig,backup,lok,faceid",
    },
    "cs": {
        "subtitle": "Soukromý šifrovaný trezor",
        "promotional_text": "Fotky a videa přímo v aplikaci — AES-256 lokálně, bez cloudu. SecretSnap Pro 7 dní zdarma.",
        "description": f"""SecretSnap je soukromý trezor pro fotky, videa a audio — pořízené v aplikaci a lokálně šifrované na iPhonu. Bez účtu, bez cloudu.

🔒 SOUKROMÍ NA ZAŘÍZENÍ
• Šifrování AES-256
• Plně offline · Face ID / Touch ID
• Odděleno od systémových Fotek

📸 ZÁZNAM V APLIKACI
• Fotoaparát, video a hlasové poznámky přímo do trezoru
• Alba, řazení, filtry
• Platnost záznamu s automatickým smazáním
• Export pouze když chcete

🛡 BEZPEČNOST
• Upozornění na vniknutí · Nouzové uzamčení
• Návnadové heslo (Pro) · Obnova hesla

💾 Šifrovaná záloha (Pro)

SecretSnap Pro: záznam, záloha, návnada, upozornění

Zdarma: heslo trezoru, biometrie, obnova

Týdenní · Měsíční · Roční (7 dní zdarma) · Doživotní

{SUPPORT_BLOCK}""",
        "keywords": "soukromý,foto,trezor,šifrování,záznam,offline,bezpečný,záloha,návnada,faceid",
    },
    "hr": {
        "subtitle": "Privatni šifrirani trezor",
        "promotional_text": "Snimaj fotke i video u aplikaciji — AES-256 lokalno, bez oblaka. SecretSnap Pro 7 dana besplatno.",
        "description": f"""SecretSnap je privatni trezor za fotografije, video i audio — snimljen u aplikaciji i lokalno šifriran na iPhoneu. Bez računa, bez oblaka.

🔒 PRIVATNOST NA UREĐAJU
• AES-256 enkripcija
• Potpuno offline · Face ID / Touch ID
• Odvojeno od sistemskih Fotografija

📸 SNIMANJE U APLIKACIJI
• Kamera, video i glasovne bilješke izravno u trezor
• Albumi, sortiranje, filtri
• Valjanost snimke s automatskim brisanjem
• Izvoz samo kad želite

🛡 SIGURNOST
• Upozorenje na upad · Hitno zaključavanje
• Mamac lozinka (Pro) · Oporavak lozinke

💾 Šifrirana sigurnosna kopija (Pro)

SecretSnap Pro: snimanje, backup, mamac, upozorenja

Besplatno: lozinka trezora, biometrija, oporavak

Tjedno · Mjesečno · Godišnje (7 dana besplatno) · Doživotno

{SUPPORT_BLOCK}""",
        "keywords": "privatno,foto,trezor,šifriranje,snimanje,offline,sigurno,backup,mamac,faceid",
    },
    "ro": {
        "subtitle": "Seif privat criptat local",
        "promotional_text": "Capturează foto și video în aplicație — AES-256 local, fără cloud. SecretSnap Pro 7 zile gratuit.",
        "description": f"""SecretSnap este un seif privat pentru foto, video și audio — capturate în aplicație și criptate local pe iPhone. Fără cont, fără cloud.

🔒 CONFIDENȚIALITATE LOCALĂ
• Criptare AES-256
• Complet offline · Face ID / Touch ID
• Izolat de Fotografii sistem

📸 CAPTURĂ ÎN APLICAȚIE
• Cameră, video și note vocale direct în seif
• Albume, sortare, filtre
• Valabilitate captură cu ștergere automată
• Export la cerere

🛡 SECURITATE
• Alertă de intruziune · Blocare de urgență
• Parolă momeală (Pro) · Recuperare parolă

💾 Backup criptat (Pro)

SecretSnap Pro: captură, backup, momeală, alerte

Gratuit: parolă seif, biometrie, recuperare

Săptămânal · Lunar · Anual (7 zile gratuit) · Pe viață

{SUPPORT_BLOCK}""",
        "keywords": "privat,foto,seif,criptare,captură,offline,securizat,backup,momeală,faceid",
    },
    "sv": {
        "subtitle": "Privat krypterat fotovalv",
        "promotional_text": "Ta foton och video i appen — AES-256 lokalt, ingen moln. Prova SecretSnap Pro gratis i 7 dagar.",
        "description": f"""SecretSnap är ett privat valv för foton, video och ljud — tagna i appen och krypterade lokalt på din iPhone. Inget konto, ingen molnlagring.

🔒 100% LOKALT
• AES-256-kryptering
• Helt offline · Face ID / Touch ID
• Isolerat från systemets Bilder

📸 CAPTURE I APPEN
• Kamera, video och röstanteckningar direkt till valvet
• Album, sortering, filter
• Giltighetstid med automatisk radering
• Exportera när du vill

🛡 SÄKERHET
• Intrångslarm · Nödlåsning
• Locklösenord (Pro) · Lösenordsåterställning

💾 Krypterad backup (Pro)

SecretSnap Pro: capture, backup, lock, larm

Gratis: valvlösenord, biometri, återställning

Veckovis · Månadsvis · Årsvis (7 dagar gratis) · Livstid

{SUPPORT_BLOCK}""",
        "keywords": "privat,foto,valv,kryptering,capture,offline,säker,backup,lock,faceid",
    },
    "sk": {
        "subtitle": "Súkromný šifrovaný trezor",
        "promotional_text": "Fotky a videá priamo v aplikácii — AES-256 lokálne, bez cloudu. SecretSnap Pro 7 dní zadarmo.",
        "description": f"""SecretSnap je súkromný trezor pre fotky, videá a audio — nasnímané v aplikácii a lokálne zašifrované na iPhone. Bez účtu, bez cloudu.

🔒 SÚKROMIE NA ZARIADENÍ
• Šifrovanie AES-256
• Plne offline · Face ID / Touch ID
• Oddelené od systémových Fotiek

📸 ZÁZNAM V APLIKÁCII
• Fotoaparát, video a hlasové poznámky priamo do trezora
• Albumy, triedenie, filtre
• Platnosť záznamu s automatickým vymazaním
• Export len keď chcete

🛡 BEZPEČNOSŤ
• Upozornenie na vniknutie · Núdzové uzamknutie
• Návnadové heslo (Pro) · Obnova hesla

💾 Šifrovaná záloha (Pro)

SecretSnap Pro: záznam, záloha, návnada, upozornenia

Zadarmo: heslo trezora, biometria, obnova

Týždenné · Mesačné · Ročné (7 dní zadarmo) · Doživotné

{SUPPORT_BLOCK}""",
        "keywords": "súkromný,foto,trezor,šifrovanie,záznam,offline,bezpečný,záloha,návnada,faceid",
    },
    "sl": {
        "subtitle": "Zasebni šifriran trezor",
        "promotional_text": "Fotografije in video v aplikaciji — AES-256 lokalno, brez oblaka. SecretSnap Pro 7 dni brezplačno.",
        "description": f"""SecretSnap je zasebni trezor za fotografije, video in zvok — posnet v aplikaciji in lokalno šifriran na iPhonu. Brez računa, brez oblaka.

🔒 ZASEBNOST NA NAPRAVI
• Šifriranje AES-256
• Popolnoma brez povezave · Face ID / Touch ID
• Ločeno od sistemskih Fotografij

📸 SNEMANJE V APLIKACIJI
• Kamera, video in glasovne opombe neposredno v trezor
• Albumi, razvrščanje, filtri
• Veljavnost posnetka s samodejnim brisanjem
• Izvoz le, ko želite

🛡 VARNOST
• Opozorilo o vdoru · Nujno zaklepanje
• Vaba geslo (Pro) · Obnova gesla

💾 Šifrirana varnostna kopija (Pro)

SecretSnap Pro: snemanje, backup, vaba, opozorila

Brezplačno: geslo trezorja, biometrija, obnova

Tedensko · Mesečno · Letno (7 dni brezplačno) · Doživljenjsko

{SUPPORT_BLOCK}""",
        "keywords": "zasebno,foto,trezor,šifriranje,snemanje,offline,varno,backup,vaba,faceid",
    },
    "uk": {
        "subtitle": "Приватне зашифроване сховище",
        "promotional_text": "Знімайте фото та відео в додатку — AES-256 локально, без хмари. SecretSnap Pro 7 днів безкоштовно.",
        "description": f"""SecretSnap — приватне сховище для фото, відео та аудіо — зняте в додатку та зашифроване локально на iPhone. Без облікового запису, без хмари.

🔒 ЛИШЕ НА ПРИСТРОЇ
• Шифрування AES-256
• Повністю офлайн · Face ID / Touch ID
• Окремо від системних Фото

📸 ЗЙОМКА В ДОДАТКУ
• Камера, відео та голосові нотатки прямо в сховище
• Альбоми, сортування, фільтри
• Термін зйомки з авто-видаленням
• Експорт лише за вашим рішенням

🛡 БЕЗПЕКА
• Сповіщення про вторгнення · Аварійне блокування
• Приманка-пароль (Pro) · Відновлення пароля

💾 Зашифрована резервна копія (Pro)

SecretSnap Pro: зйомка, backup, приманка, сповіщення

Безкоштовно: пароль сховища, біометрія, відновлення

Щотижня · Щомісяця · Щороку (7 днів безкоштовно) · Назавжди

{SUPPORT_BLOCK}""",
        "keywords": "приват,фото,сховище,шифр,зйомка,офлайн,безпека,backup,приманка,faceid",
    },
    "el": {
        "subtitle": "Ιδιωτικό κρυπτογραφημένο vault",
        "promotional_text": "Λήψη φωτογραφιών & βίντεο στην εφαρμογή — AES-256 τοπικά, χωρίς cloud. SecretSnap Pro 7 ημέρες δωρεάν.",
        "description": f"""Το SecretSnap είναι ιδιωτικό θησαυροφυλάκιο για φωτογραφίες, βίντεο και ήχο — ληφθέντα στην εφαρμογή και κρυπτογραφημένα τοπικά στο iPhone. Χωρίς λογαριασμό, χωρίς cloud.

🔒 100% ΤΟΠΙΚΑ
• Κρυπτογράφηση AES-256
• Πλήρως offline · Face ID / Touch ID
• Απομονωμένο από τις Φωτογραφίες συστήματος

📸 ΛΗΨΗ ΣΤΗΝ ΕΦΑΡΜΟΓΗ
• Κάμερα, βίντεο και φωνητικές σημειώσεις απευθείας στο θησαυροφυλάκιο
• Άλμπουμ, ταξινόμηση, φίλτρα
• Ισχύς λήψης με αυτόματη διαγραφή
• Εξαγωγή μόνο όταν θέλετε

🛡 ΑΣΦΑΛΕΙΑ
• Ειδοποίηση εισβολής · Έκτακτο κλείδωμα
• Κωδικός-δόλωμα (Pro) · Ανάκτηση κωδικού

💾 Κρυπτογραφημένο backup (Pro)

SecretSnap Pro: λήψη, backup, δόλωμα, ειδοποιήσεις

Δωρεάν: κωδικός θησαυροφυλακίου, βιομετρικά, ανάκτηση

Εβδομαδιαία · Μηνιαία · Ετήσια (7 ημέρες δωρεάν) · Διά βίου

{SUPPORT_BLOCK}""",
        "keywords": "ιδιωτικό,φωτο,θησαυροφυλάκιο,κρυπτογράφηση,λήψη,offline,ασφαλές,backup,δόλωμα,faceid",
    },
    "hu": {
        "subtitle": "Privát titkosított fotótároló",
        "promotional_text": "Fotók és videók az appban — AES-256 helyi titkosítás, felhő nélkül. SecretSnap Pro 7 nap ingyen.",
        "description": f"""A SecretSnap privát tároló fotókhoz, videókhoz és hanghoz — az appban rögzítve és helyileg titkosítva az iPhone-on. Nincs fiók, nincs felhő.

🔒 100% ESZKÖZÖN
• AES-256 titkosítás
• Teljesen offline · Face ID / Touch ID
• Elkülönítve a rendszer Fotóktól

📸 RÖGZÍTÉS AZ APPBAN
• Kamera, videó és hangjegyzetek egyenesen a tárolóba
• Albumok, rendezés, szűrők
• Rögzítés érvényessége automatikus törléssel
• Export csak ha szeretné

🛡 BIZTONSÁG
• Behatolás riasztás · Vészhelyzeti zár
• Csalétek jelszó (Pro) · Jelszó-visszaállítás

💾 Titkosított biztonsági mentés (Pro)

SecretSnap Pro: rögzítés, backup, csalétek, riasztások

Ingyenes: tároló jelszó, biometria, visszaállítás

Heti · Havi · Éves (7 nap ingyen) · Élethosszig

{SUPPORT_BLOCK}""",
        "keywords": "privát,fotó,tároló,titkosítás,rögzítés,offline,biztonságos,backup,csalétek,faceid",
    },
    "da": {
        "subtitle": "Privat krypteret fotoboks",
        "promotional_text": "Tag fotos og video i appen — AES-256 lokalt, ingen cloud. Prøv SecretSnap Pro gratis i 7 dage.",
        "description": f"""SecretSnap er en privat boks til fotos, video og lyd — optaget i appen og krypteret lokalt på din iPhone. Ingen konto, ingen cloud.

🔒 100% LOKALT
• AES-256-kryptering
• Fuldt offline · Face ID / Touch ID
• Adskilt fra systemets Fotos

📸 OPTAG I APPEN
• Kamera, video og stemmememoer direkte i boksen
• Albums, sortering, filtre
• Optagelsesgyldighed med auto-sletning
• Eksport når du vil

🛡 SIKKERHED
• Indbrudsalarm · Nødlåsning
• Lokke-adgangskode (Pro) · Gendannelse af adgangskode

💾 Krypteret backup (Pro)

SecretSnap Pro: optag, backup, lok, alarmer

Gratis: boks-adgangskode, biometri, gendannelse

Ugentlig · Månedlig · Årlig (7 dage gratis) · Livstid

{SUPPORT_BLOCK}""",
        "keywords": "privat,foto,boks,kryptering,optag,offline,sikker,backup,lok,faceid",
    },
    "fi": {
        "subtitle": "Yksityinen salattu holvi",
        "promotional_text": "Ota kuvia ja videoita sovelluksessa — AES-256 paikallisesti, ei pilveä. SecretSnap Pro 7 päivää ilmaiseksi.",
        "description": f"""SecretSnap on yksityinen holvi valokuville, videoille ja äänelle — kuvattu sovelluksessa ja salattu paikallisesti iPhonessa. Ei tiliä, ei pilveä.

🔒 100% PAIKALLISESTI
• AES-256-salaus
• Täysin offline · Face ID / Touch ID
• Erotettu järjestelmän Kuvat-sovelluksesta

📸 KUVAUS SOVELLUKSESSA
• Kamera, video ja äänimuistiot suoraan holviin
• Albumit, lajittelu, suodattimet
• Kuvausvoimassaolo automaattisella poistolla
• Vienti vain kun haluat

🛡 TURVALLISUUS
• Murtohälytys · Hätälukitus
• Houkutteleva salasana (Pro) · Salasanan palautus

💾 Salattu varmuuskopio (Pro)

SecretSnap Pro: kuvaus, backup, houkutin, hälytykset

Ilmainen: holvin salasana, biometria, palautus

Viikoittain · Kuukausittain · Vuosittain (7 päivää ilmaiseksi) · Elinikäinen

{SUPPORT_BLOCK}""",
        "keywords": "yksityinen,kuva,holvi,salaus,kuvaus,offline,turvallinen,backup,houkutin,faceid",
    },
    "nb": {
        "subtitle": "Privat kryptert fotoboks",
        "promotional_text": "Ta bilder og video i appen — AES-256 lokalt, ingen sky. Prøv SecretSnap Pro gratis i 7 dager.",
        "description": f"""SecretSnap er en privat boks for bilder, video og lyd — tatt i appen og kryptert lokalt på iPhone. Ingen konto, ingen sky.

🔒 100% LOKALT
• AES-256-kryptering
• Helt offline · Face ID / Touch ID
• Adskilt fra systemets Bilder

📸 OPPTAK I APPEN
• Kamera, video og talemeldinger rett i boksen
• Album, sortering, filtre
• Opptaksgyldighet med auto-sletting
• Eksport når du vil

🛡 SIKKERHET
• Innbruddsalarm · Nødlåsing
• Lokke-passord (Pro) · Passordgjenoppretting

💾 Kryptert sikkerhetskopi (Pro)

SecretSnap Pro: opptak, backup, lok, alarmer

Gratis: boks-passord, biometri, gjenoppretting

Ukentlig · Månedlig · Årlig (7 dager gratis) · Livstid

{SUPPORT_BLOCK}""",
        "keywords": "privat,bilde,boks,kryptering,opptak,offline,sikker,backup,lok,faceid",
    },
    "ca": {
        "subtitle": "Caixa forta privada xifrada",
        "promotional_text": "Captura fotos i vídeos a l'app — AES-256 local, sense núvol. Prova SecretSnap Pro 7 dies gratis.",
        "description": f"""SecretSnap és una caixa forta privada per a fotos, vídeos i àudio — capturats a l'app i xifrats localment a l'iPhone. Sense compte, sense núvol.

🔒 100% LOCAL
• Xifratge AES-256
• Completament fora de línia · Face ID / Touch ID
• Aïllat de l'app Fotos del sistema

📸 CAPTURA A L'APP
• Càmera, vídeo i notes de veu directament a la caixa forta
• Àlbums, ordenació, filtres
• Validesa de captura amb auto-esborrat
• Exporta només quan vulguis

🛡 SEGURETAT
• Alerta d'intrusió · Bloqueig d'emergència
• Contrasenya engany (Pro) · Recuperació de contrasenya

💾 Còpia xifrada (Pro)

SecretSnap Pro: captura, backup, engany, alertes

Gratis: contrasenya caixa forta, biometria, recuperació

Setmanal · Mensual · Anual (7 dies gratis) · Per sempre

{SUPPORT_BLOCK}""",
        "keywords": "privat,foto,caixa,xifrar,captura,offline,segur,backup,engany,faceid",
    },
    "tr": {
        "subtitle": "Özel şifreli fotoğraf kasası",
        "promotional_text": "Uygulamada fotoğraf ve video çekin — AES-256 yerel şifreleme, bulut yok. SecretSnap Pro 7 gün ücretsiz.",
        "description": f"""SecretSnap, iPhone'da uygulama içinde çekilen fotoğraf, video ve ses için özel bir kasadır — yerel olarak şifrelenir. Hesap yok, bulut yok.

🔒 CİHAZDA %100 GİZLİLİK
• AES-256 şifreleme
• Tamamen çevrimdışı · Face ID / Touch ID
• Sistem Fotoğraflar'dan ayrı

📸 UYGULAMADA ÇEKİM
• Kamera, video ve ses notları doğrudan kasaya
• Albümler, sıralama, filtreler
• Çekim geçerliliği ile otomatik silme
• İstediğinizde dışa aktarma

🛡 GELİŞMİŞ GÜVENLİK
• İzinsiz giriş uyarısı · Acil kilitleme
• Yem şifre (Pro) · Şifre kurtarma

💾 Şifreli yedekleme (Pro)

SecretSnap Pro: çekim, yedek, yem, uyarılar

Ücretsiz: kasa şifresi, biyometri, kurtarma

Haftalık · Aylık · Yıllık (7 gün ücretsiz) · Ömür boyu

{SUPPORT_BLOCK}""",
        "keywords": "özel,fotoğraf,kasa,şifreleme,çekim,çevrimdışı,güvenli,yedek,yem,faceid",
    },
    "ms": {
        "subtitle": "Peti foto sulit disulitkan",
        "promotional_text": "Tangkap foto & video dalam app — AES-256 tempatan, tiada awan. SecretSnap Pro percuma 7 hari.",
        "description": f"""SecretSnap ialah peti sulit untuk foto, video dan audio — ditangkap dalam app dan disulitkan tempatan di iPhone. Tiada akaun, tiada awan.

🔒 100% TEMPATAN
• Penyulitan AES-256
• Sepenuhnya luar talian · Face ID / Touch ID
• Terpisah dari Foto sistem

📸 TANGKAP DALAM APP
• Kamera, video dan memo suara terus ke peti
• Album, susunan, penapis
• Tempoh tangkapan dengan auto-padam
• Eksport bila anda mahu

🛡 KESELAMATAN
• Amaran pencerobohan · Kunci kecemasan
• Kata laluan umpan (Pro) · Pemulihan kata laluan

💾 Sandaran disulitkan (Pro)

SecretSnap Pro: tangkap, sandaran, umpan, amaran

Percuma: kata laluan peti, biometrik, pemulihan

Mingguan · Bulanan · Tahunan (7 hari percuma) · Seumur hidup

{SUPPORT_BLOCK}""",
        "keywords": "sulit,foto,peti,sulitkan,tangkap,luartalian,selamat,sandaran,umpan,faceid",
    },
    "id": {
        "subtitle": "Brankas privat terenkripsi",
        "promotional_text": "Ambil foto & video di app — AES-256 lokal, tanpa cloud. SecretSnap Pro gratis 7 hari.",
        "description": f"""SecretSnap adalah brankas privat untuk foto, video, dan audio — diambil di app dan dienkripsi lokal di iPhone. Tanpa akun, tanpa cloud.

🔒 100% DI PERANGKAT
• Enkripsi AES-256
• Sepenuhnya offline · Face ID / Touch ID
• Terpisah dari Foto sistem

📸 AMBIL DI APP
• Kamera, video, dan memo suara langsung ke brankas
• Album, pengurutan, filter
• Masa berlaku tangkapan dengan hapus otomatis
• Ekspor saat Anda mau

🛡 KEAMANAN
• Peringatan intrusi · Kunci darurat
• Kata sandi umpan (Pro) · Pemulihan kata sandi

💾 Cadangan terenkripsi (Pro)

SecretSnap Pro: tangkap, cadangan, umpan, peringatan

Gratis: kata sandi brankas, biometrik, pemulihan

Mingguan · Bulanan · Tahunan (7 hari gratis) · Seumur hidup

{SUPPORT_BLOCK}""",
        "keywords": "privat,foto,brankas,enkripsi,tangkap,offline,aman,cadangan,umpan,faceid",
    },
}

EXTRA_WHATS_NEW: dict[str, str] = {
    "hi": """SecretSnap में आपका स्वागत है!

• फोटो, वीडियो और ऑडियो के लिए AES-256 स्थानीय एन्क्रिप्शन
• ऐप में कैप्चर — कैमरा, वीडियो और वॉइस मेमो
• Decoy Password और नकली वॉल्ट (Pro)
• Intrusion alerts और emergency lock
• एन्क्रिप्टेड बैकअप और रिस्टोर (Pro)
• SecretSnap Pro सब्सक्रिप्शन""",
    "bn": """SecretSnap-এ স্বাগতম!

• ছবি, ভিডিও ও অডিওর জন্য AES-256 স্থানীয় এনক্রিপশন
• অ্যাপে ক্যাপচার — ক্যামেরা, ভিডিও ও ভয়েস মেমো
• Decoy Password ও নকল ভল্ট (Pro)
• Intrusion alerts ও emergency lock
• এনক্রিপ্টেড ব্যাকআপ ও পুনরুদ্ধার (Pro)
• SecretSnap Pro সাবস্ক্রিপশন""",
    "pa": """SecretSnap ਵਿੱਚ ਤੁਹਾਡਾ ਸਵਾਗਤ ਹੈ!

• ਫੋਟੋ, ਵੀਡੀਓ ਅਤੇ ਆਡੀਓ ਲਈ AES-256 ਲੋਕਲ ਐਨਕ੍ਰਿਪਸ਼ਨ
• ਐਪ ਵਿੱਚ ਕੈਪਚਰ — ਕੈਮਰਾ, ਵੀਡੀਓ ਅਤੇ ਵੌਇਸ ਮੇਮੋ
• Decoy Password ਅਤੇ ਨਕਲੀ ਵਾਲਟ (Pro)
• Intrusion alerts ਅਤੇ emergency lock
• ਐਨਕ੍ਰਿਪਟ ਬੈਕਅੱਪ ਅਤੇ ਰੀਸਟੋਰ (Pro)
• SecretSnap Pro ਸਬਸਕ੍ਰਿਪਸ਼ਨ""",
    "mr": """SecretSnap मध्ये आपले स्वागत आहे!

• फोटो, व्हिडिओ आणि ऑडिओसाठी AES-256 स्थानिक एन्क्रिप्शन
• अॅपमध्ये कॅप्चर — कॅमेरा, व्हिडिओ आणि व्हॉइस मेमो
• Decoy Password आणि नकली व्हॉल्ट (Pro)
• Intrusion alerts आणि emergency lock
• एन्क्रिप्टेड बॅकअप आणि पुनर्स्थापना (Pro)
• SecretSnap Pro सबस्क्रिप्शन""",
    "ml": """SecretSnap-ലേക്ക് സ്വാഗതം!

• ഫോട്ടോ, വീഡിയോ, ഓഡിയോയ്‌ക്ക് AES-256 ലോക്കൽ എൻക്രിപ്ഷൻ
• ആപ്പിൽ കാപ്ചർ — ക്യാമറ, വീഡിയോ, വോയിസ് മെമോ
• Decoy Password & നകലി വോൾട്ട് (Pro)
• Intrusion alerts & emergency lock
• എൻക്രിപ്റ്റ് ബാക്കപ്പ് & റിസ്റ്റോർ (Pro)
• SecretSnap Pro സബ്‌സ്‌ക്രിപ്ഷനുകൾ""",
    "ta": """SecretSnap-க்கு வரவேற்கிறோம்!

• புகைப்படம், வீடியோ & ஆடியோவுக்கு AES-256 உள்ளூர் குறியாக்கம்
• ஆப்பில் பிடிப்பு — கேமரா, வீடியோ & குரல் மெமோ
• Decoy Password & போலி பெட்டகம் (Pro)
• Intrusion alerts & emergency lock
• குறியாக்க பேக்அப் & மீட்டமைப்பு (Pro)
• SecretSnap Pro சந்தாக்கள்""",
    "te": """SecretSnapకు స్వాగతం!

• ఫోటో, వీడియో & ఆడియోకు AES-256 లోకల్ ఎన్‌క్రిప్షన్
• యాప్‌లో క్యాప్చర్ — కెమెరా, వీడియో & వాయిస్ మెమో
• Decoy Password & నకిలీ వాల్ట్ (Pro)
• Intrusion alerts & emergency lock
• ఎన్‌క్రిప్ట్ బ్యాకప్ & రిస్టోర్ (Pro)
• SecretSnap Pro సబ్‌స్క్రిప్షన్‌లు""",
    "kn": """SecretSnap ಗೆ ಸ್ವಾಗತ!

• ಫೋಟೋ, ವೀಡಿಯೋ & ಆಡಿಯೋಗೆ AES-256 ಸ್ಥಳೀಯ ಎನ್‌ಕ್ರಿಪ್ಷನ್
• ಆ್ಯಪ್‌ನಲ್ಲಿ ಕ್ಯಾಪ್ಚರ್ — ಕ್ಯಾಮರಾ, ವೀಡಿಯೋ & ವಾಯ್ಸ್ ಮೆಮೊ
• Decoy Password & ನಕಲಿ ವಾಲ್ಟ್ (Pro)
• Intrusion alerts & emergency lock
• ಎನ್‌ಕ್ರಿಪ್ಟ್ ಬ್ಯಾಕಪ್ & ರಿಸ್ಟೋರ್ (Pro)
• SecretSnap Pro ಚಂದಾದಾರಿಕೆಗಳು""",
    "gu": """SecretSnap માં આપનું સ્વાગત છે!

• ફોટો, વીડિયો અને ઑડિયો માટે AES-256 લોકલ એન્ક્રિપ્શન
• એપમાં કેપ્ચર — કેમેરા, વીડિયો અને વૉઇસ મેમો
• Decoy Password અને નકલી વૉલ્ટ (Pro)
• Intrusion alerts અને emergency lock
• એન્ક્રિપ્ટ બેકઅપ અને રિસ્ટોર (Pro)
• SecretSnap Pro સબ્સ્ક્રિપ્શન""",
    "or": """SecretSnap କୁ ସ୍ୱାଗତ!

• ଫଟୋ, ଭିଡିଓ ଓ ଅଡିଓ ପାଇଁ AES-256 ସ୍ଥାନୀୟ ଏନକ୍ରିପ୍ସନ
• ଆପ୍‌ରେ କ୍ୟାପଚର — କ୍ୟାମେରା, ଭିଡିଓ ଓ ଭଏସ୍ ମେମୋ
• Decoy Password ଓ ନକଲି ଭଲ୍ଟ (Pro)
• Intrusion alerts ଓ emergency lock
• ଏନକ୍ରିପ୍ଟ ବ୍ୟାକଅପ୍ ଓ ପୁନରୁଦ୍ଧାର (Pro)
• SecretSnap Pro ସବସ୍କ୍ରିପ୍ସନ""",
    "pl": """Witamy w SecretSnap!

• Lokalne szyfrowanie AES-256 dla zdjęć, filmów i audio
• Nagrywanie w aplikacji — aparat, wideo i notatki głosowe
• Hasło-przynęta i fałszywy sejf (Pro)
• Alerty włamania i blokada awaryjna
• Szyfrowana kopia i przywracanie (Pro)
• Subskrypcje SecretSnap Pro""",
    "nl": """Welkom bij SecretSnap!

• AES-256 lokale versleuteling voor foto's, video's en audio
• Vastleggen in de app — camera, video en spraakmemo's
• Lokwachtwoord en nepkist (Pro)
• Inbraakalarmen en noodvergrendeling
• Versleutelde backup en herstel (Pro)
• SecretSnap Pro-abonnementen""",
    "cs": """Vítejte v SecretSnap!

• Lokální šifrování AES-256 pro fotky, videa a audio
• Záznam v aplikaci — fotoaparát, video a hlasové poznámky
• Návnadové heslo a falešný trezor (Pro)
• Upozornění na vniknutí a nouzové uzamčení
• Šifrovaná záloha a obnova (Pro)
• Předplatné SecretSnap Pro""",
    "hr": """Dobrodošli u SecretSnap!

• Lokalno AES-256 šifriranje fotografija, videa i audiozapisa
• Snimanje u aplikaciji — kamera, video i glasovne bilješke
• Mamac lozinka i lažni trezor (Pro)
• Upozorenja na upad i hitno zaključavanje
• Šifrirana sigurnosna kopija i obnova (Pro)
• SecretSnap Pro pretplate""",
    "ro": """Bun venit la SecretSnap!

• Criptare AES-256 locală pentru foto, video și audio
• Captură în aplicație — cameră, video și note vocale
• Parolă momeală și seif fals (Pro)
• Alerte de intruziune și blocare de urgență
• Backup criptat și restaurare (Pro)
• Abonamente SecretSnap Pro""",
    "sv": """Välkommen till SecretSnap!

• AES-256 lokal kryptering för foton, video och ljud
• Capture i appen — kamera, video och röstanteckningar
• Locklösenord och falskt valv (Pro)
• Intrångslarm och nödlåsning
• Krypterad backup och återställning (Pro)
• SecretSnap Pro-prenumerationer""",
    "sk": """Vitajte v SecretSnap!

• Lokálne šifrovanie AES-256 pre fotky, videá a audio
• Záznam v aplikácii — fotoaparát, video a hlasové poznámky
• Návnadové heslo a falošný trezor (Pro)
• Upozornenia na vniknutie a núdzové uzamknutie
• Šifrovaná záloha a obnova (Pro)
• Predplatné SecretSnap Pro""",
    "sl": """Dobrodošli v SecretSnap!

• Lokalno AES-256 šifriranje fotografij, videov in zvoka
• Snemanje v aplikaciji — kamera, video in glasovne opombe
• Vaba geslo in lažni trezor (Pro)
• Opozorila o vdoru in nujno zaklepanje
• Šifrirana varnostna kopija in obnova (Pro)
• Naročnine SecretSnap Pro""",
    "uk": """Ласкаво просимо до SecretSnap!

• Локальне шифрування AES-256 для фото, відео та аудіо
• Зйомка в додатку — камера, відео та голосові нотатки
• Приманка-пароль і фальшиве сховище (Pro)
• Сповіщення про вторгнення та аварійне блокування
• Зашифрована резервна копія та відновлення (Pro)
• Підписки SecretSnap Pro""",
    "el": """Καλώς ήρθατε στο SecretSnap!

• Τοπική κρυπτογράφηση AES-256 για φωτογραφίες, βίντεο και ήχο
• Λήψη στην εφαρμογή — κάμερα, βίντεο και φωνητικές σημειώσεις
• Κωδικός-δόλωμα και ψεύτικο θησαυροφυλάκιο (Pro)
• Ειδοποιήσεις εισβολής και έκτακτο κλείδωμα
• Κρυπτογραφημένο backup και επαναφορά (Pro)
• Συνδρομές SecretSnap Pro""",
    "hu": """Üdvözöljük a SecretSnapben!

• AES-256 helyi titkosítás fotókhoz, videókhoz és hanghoz
• Rögzítés az appban — kamera, videó és hangjegyzetek
• Csalétek jelszó és hamis tároló (Pro)
• Behatolás riasztások és vészhelyzeti zár
• Titkosított biztonsági mentés és visszaállítás (Pro)
• SecretSnap Pro előfizetések""",
    "da": """Velkommen til SecretSnap!

• AES-256 lokal kryptering til fotos, video og lyd
• Optag i appen — kamera, video og stemmememoer
• Lokke-adgangskode og falsk boks (Pro)
• Indbrudsalarmer og nødlåsning
• Krypteret backup og gendannelse (Pro)
• SecretSnap Pro-abonnementer""",
    "fi": """Tervetuloa SecretSnapin pariin!

• AES-256 paikallinen salaus valokuville, videoille ja äänelle
• Kuvaus sovelluksessa — kamera, video ja äänimuistiot
• Houkutteleva salasana ja väärennetty holvi (Pro)
• Murtohälytykset ja hätälukitus
• Salattu varmuuskopio ja palautus (Pro)
• SecretSnap Pro -tilaukset""",
    "nb": """Velkommen til SecretSnap!

• AES-256 lokal kryptering for bilder, video og lyd
• Opptak i appen — kamera, video og talemeldinger
• Lokke-passord og falsk boks (Pro)
• Innbruddsalarmer og nødlåsing
• Kryptert sikkerhetskopi og gjenoppretting (Pro)
• SecretSnap Pro-abonnementer""",
    "ca": """Benvingut a SecretSnap!

• Xifratge AES-256 local per a fotos, vídeos i àudio
• Captura a l'app — càmera, vídeo i notes de veu
• Contrasenya engany i caixa forta falsa (Pro)
• Alertes d'intrusió i bloqueig d'emergència
• Còpia xifrada i restauració (Pro)
• Subscripcions SecretSnap Pro""",
    "tr": """SecretSnap'e hoş geldiniz!

• Fotoğraf, video ve ses için AES-256 yerel şifreleme
• Uygulamada çekim — kamera, video ve ses notları
• Yem şifre ve sahte kasa (Pro)
• İzinsiz giriş uyarıları ve acil kilitleme
• Şifreli yedekleme ve geri yükleme (Pro)
• SecretSnap Pro abonelikleri""",
    "ms": """Selamat datang ke SecretSnap!

• Penyulitan AES-256 tempatan untuk foto, video & audio
• Tangkap dalam app — kamera, video & memo suara
• Kata laluan umpan & peti palsu (Pro)
• Amaran pencerobohan & kunci kecemasan
• Sandaran disulitkan & pemulihan (Pro)
• Langganan SecretSnap Pro""",
    "id": """Selamat datang di SecretSnap!

• Enkripsi AES-256 lokal untuk foto, video & audio
• Ambil di app — kamera, video & memo suara
• Kata sandi umpan & brankas palsu (Pro)
• Peringatan intrusi & kunci darurat
• Cadangan terenkripsi & pemulihan (Pro)
• Langganan SecretSnap Pro""",
}

EXTRA_CAPTIONS: dict[str, list[dict[str, str]]] = {
    "hi": [
        {"headline": "आपका निजी वॉल्ट", "subline": "डिवाइस पर एन्क्रिप्ट। क्लाउड में कभी नहीं।"},
        {"headline": "कैप्चर और व्यवस्थित करें", "subline": "ऐप में फोटो, वीडियो और वॉइस मेमो"},
        {"headline": "घुसपैठ अलर्ट", "subline": "गलत पासवर्ड? लॉग करें — और फोटो लें।"},
        {"headline": "भ्रामक मोड", "subline": "भ्रामक पासवर्ड नकली वॉल्ट खोलता है"},
        {"headline": "SecretSnap Pro", "subline": "7 दिन मुफ्त · बैकअप · पूर्ण सुरक्षा"},
    ],
    "bn": [
        {"headline": "আপনার ব্যক্তিগত ভল্ট", "subline": "ডিভাইসে এনক্রিপ্ট। ক্লাউডে কখনো নয়।"},
        {"headline": "ক্যাপচার ও সাজান", "subline": "অ্যাপে ছবি, ভিডিও ও ভয়েস মেমো"},
        {"headline": "অনুপ্রবেশ সতর্কতা", "subline": "ভুল পাসওয়ার্ড? লগ করুন — ছবি তুলুন।"},
        {"headline": "ছদ্মবেশ মোড", "subline": "প্রতারণা পাসওয়ার্ড নকল ভল্ট খোলে"},
        {"headline": "SecretSnap Pro", "subline": "৭ দিন বিনামূল্যে · ব্যাকআপ · সম্পূর্ণ নিরাপত্তা"},
    ],
    "pa": [
        {"headline": "ਤੁਹਾਡਾ ਨਿੱਜੀ ਵਾਲਟ", "subline": "ਡਿਵਾਈਸ 'ਤੇ ਐਨਕ੍ਰਿਪਟ। ਕਲਾਊਡ ਵਿੱਚ ਕਦੇ ਨਹੀਂ।"},
        {"headline": "ਕੈਪਚਰ ਅਤੇ ਵਿਵਸਥਿਤ", "subline": "ਐਪ ਵਿੱਚ ਫੋਟੋ, ਵੀਡੀਓ ਅਤੇ ਵੌਇਸ ਮੇਮੋ"},
        {"headline": "ਘੁਸਪੈਠ ਅਲਰਟ", "subline": "ਗਲਤ ਪਾਸਵਰਡ? ਲਾਗ ਕਰੋ — ਫੋਟੋ ਲਵੋ।"},
        {"headline": "ਛਦਮ ਰੂਪ ਮੋਡ", "subline": "ਧੋਖਾ ਪਾਸਵਰਡ ਨਕਲੀ ਵਾਲਟ ਖੋਲ੍ਹਦਾ ਹੈ"},
        {"headline": "SecretSnap Pro", "subline": "7 ਦਿਨ ਮੁਫ਼ਤ · ਬੈਕਅੱਪ · ਪੂਰੀ ਸੁਰੱਖਿਆ"},
    ],
    "mr": [
        {"headline": "तुमचा खाजगी व्हॉल्ट", "subline": "डिव्हाइसवर एन्क्रिप्ट. क्लाउडमध्ये कधीच नाही."},
        {"headline": "कॅप्चर आणि व्यवस्थित", "subline": "अॅपमध्ये फोटो, व्हिडिओ आणि व्हॉइस मेमो"},
        {"headline": "घुसकाव अलर्ट", "subline": "चुकीचा पासवर्ड? लॉग करा — फोटो काढा."},
        {"headline": "वेष बदल मोड", "subline": "फसवणूक पासवर्ड नकली व्हॉल्ट उघडते"},
        {"headline": "SecretSnap Pro", "subline": "7 दिवस मोफत · बॅकअप · संपूर्ण सुरक्षा"},
    ],
    "ml": [
        {"headline": "നിങ്ങളുടെ സ്വകാര്യ വോൾട്ട്", "subline": "ഡിവൈസിൽ എൻക്രിപ്റ്റ്. ക്ലൗഡിൽ ഒരിക്കലും."},
        {"headline": "കാപ്ചർ & ക്രമീകരണം", "subline": "ആപ്പിൽ ഫോട്ടോ, വീഡിയോ, വോയിസ് മെമോ"},
        {"headline": "കടന്നുകയറ്റ അലർട്ട്", "subline": "തെറ്റായ പാസ്‌വേഡ്? ലോഗ് — ഫോട്ടോ എടുക്കൂ."},
        {"headline": "മറയ്ക്കൽ മോഡ്", "subline": "വഞ്ചന പാസ്‌വേഡ് നകലി വോൾട്ട് തുറക്കുന്നു"},
        {"headline": "SecretSnap Pro", "subline": "7 ദിവസം സൗജന്യം · ബാക്കപ്പ് · പൂർണ സുരക്ഷ"},
    ],
    "ta": [
        {"headline": "உங்கள் தனியார் பெட்டகம்", "subline": "சாதனத்தில் குறியாக்கம். க்ளவுடில் இல்லை."},
        {"headline": "பிடித்து ஒழுங்குபடுத்துங்கள்", "subline": "ஆப்பில் புகைப்படம், வீடியோ & குரல் மெமோ"},
        {"headline": "ஊடுருவல் எச்சரிக்கை", "subline": "தவறான கடவுச்சொல்? பதிவு — புகைப்படம்."},
        {"headline": "மறைவு முறை", "subline": "மயக்க கடவுச்சொல் போலி பெட்டகம் திறக்கும்"},
        {"headline": "SecretSnap Pro", "subline": "7 நாள் இலவசம் · பேக்அப் · முழு பாதுகாப்பு"},
    ],
    "te": [
        {"headline": "మీ ప్రైవేట్ వాల్ట్", "subline": "డివైస్‌లో ఎన్‌క్రిప్ట్. క్లౌడ్‌లో ఎప్పుడూ కాదు."},
        {"headline": "క్యాప్చర్ & అమరిక", "subline": "యాప్‌లో ఫోటో, వీడియో & వాయిస్ మెమో"},
        {"headline": "చొరబాటు హెచ్చరిక", "subline": "తప్పు పాస్‌వర్డ్? లాగ్ — ఫోటో తీయండి."},
        {"headline": "మారువేషం మోడ్", "subline": "మోస పాస్‌వర్డ్ నకిలీ వాల్ట్ తెరుస్తుంది"},
        {"headline": "SecretSnap Pro", "subline": "7 రోజులు ఉచితం · బ్యాకప్ · పూర్తి భద్రత"},
    ],
    "kn": [
        {"headline": "ನಿಮ್ಮ ಖಾಸಗಿ ವಾಲ್ಟ್", "subline": "ಸಾಧನದಲ್ಲಿ ಎನ್‌ಕ್ರಿಪ್ಟ್. ಕ್ಲೌಡ್‌ನಲ್ಲಿ ಎಂದಿಗೂ."},
        {"headline": "ಕ್ಯಾಪ್ಚರ್ & ಆಯೋಜನೆ", "subline": "ಆ್ಯಪ್‌ನಲ್ಲಿ ಫೋಟೋ, ವೀಡಿಯೋ & ವಾಯ್ಸ್ ಮೆಮೊ"},
        {"headline": "ನುಗ್ಗುವಿಕೆ ಎಚ್ಚರಿಕೆ", "subline": "ತಪ್ಪು ಪಾಸ್‌ವರ್ಡ್? ಲಾಗ್ — ಫೋಟೋ."},
        {"headline": "ಮರೆಮಾಡುವ ಮೋಡ್", "subline": "ಮೋಸ ಪಾಸ್‌ವರ್ಡ್ ನಕಲಿ ವಾಲ್ಟ್ ತೆರೆಯುತ್ತದೆ"},
        {"headline": "SecretSnap Pro", "subline": "7 ದಿನಗಳು ಉಚಿತ · ಬ್ಯಾಕಪ್ · ಸಂಪೂರ್ಣ ಭದ್ರತೆ"},
    ],
    "gu": [
        {"headline": "તમારું ખાનગી વૉલ્ટ", "subline": "ડિવાઇસ પર એન્ક્રિપ્ટ. ક્લાઉડમાં ક્યારેય નહીં."},
        {"headline": "કેપ્ચર અને ગોઠવો", "subline": "એપમાં ફોટો, વીડિયો અને વૉઇસ મેમો"},
        {"headline": "ઘુસણખોરી ચેતવણી", "subline": "ખોટો પાસવર્ડ? લોગ — ફોટો લો."},
        {"headline": "છદ્મ મોડ", "subline": "ધોકાદાયી પાસવર્ડ નકલી વૉલ્ટ ખોલે છે"},
        {"headline": "SecretSnap Pro", "subline": "7 દિવસ મફત · બેકઅપ · સંપૂર્ણ સુરક્ષા"},
    ],
    "or": [
        {"headline": "ଆପଣଙ୍କ ବ୍ୟକ୍ତିଗତ ଭଲ୍ଟ", "subline": "ଡିଭାଇସ୍‌ରେ ଏନକ୍ରିପ୍ଟ। କ୍ଲାଉଡ୍‌ରେ କେବେ ନୁହେଁ।"},
        {"headline": "କ୍ୟାପଚର ଓ ସଜାନ୍ତୁ", "subline": "ଆପ୍‌ରେ ଫଟୋ, ଭିଡିଓ ଓ ଭଏସ୍ ମେମୋ"},
        {"headline": "ଅନୁପ୍ରବେଶ ସତର୍କତା", "subline": "ଭୁଲ ପାସୱାର୍ଡ? ଲଗ୍ — ଫଟୋ ନିଅନ୍ତୁ।"},
        {"headline": "ଛଦ୍ମ ମୋଡ୍", "subline": "ପ୍ରତାରଣା ପାସୱାର୍ଡ ନକଲି ଭଲ୍ଟ ଖୋଲେ"},
        {"headline": "SecretSnap Pro", "subline": "7 ଦିନ ମାଗଣା · ବ୍ୟାକଅପ୍ · ସମ୍ପୂର୍ଣ୍ଣ ସୁରକ୍ଷା"},
    ],
    "pl": [
        {"headline": "Twój prywatny sejf", "subline": "Szyfrowane na urządzeniu. Nigdy w chmurze."},
        {"headline": "Nagrywaj i organizuj", "subline": "Zdjęcia, wideo i notatki głosowe w aplikacji"},
        {"headline": "Alerty włamania", "subline": "Złe hasło? Logujemy — i robimy zdjęcie."},
        {"headline": "Tryb kamuflażu", "subline": "Hasło-przynęta otwiera fałszywy sejf"},
        {"headline": "SecretSnap Pro", "subline": "7 dni gratis · Backup · Pełne bezpieczeństwo"},
    ],
    "nl": [
        {"headline": "Jouw privékluis", "subline": "Versleuteld op je apparaat. Nooit in de cloud."},
        {"headline": "Vastleggen & ordenen", "subline": "Foto's, video en spraakmemo's in de app"},
        {"headline": "Inbraakalarmen", "subline": "Verkeerd wachtwoord? Loggen — en foto maken."},
        {"headline": "Vermommodus", "subline": "Lokwachtwoord opent nepkist"},
        {"headline": "SecretSnap Pro", "subline": "7 dagen gratis · Backup · Volledige beveiliging"},
    ],
    "cs": [
        {"headline": "Váš soukromý trezor", "subline": "Šifrováno v zařízení. Nikdy v cloudu."},
        {"headline": "Nahrávejte a organizujte", "subline": "Fotky, video a hlasové poznámky v aplikaci"},
        {"headline": "Upozornění na vniknutí", "subline": "Špatné heslo? Zaznamenáme — a vyfotíme."},
        {"headline": "Maskovací režim", "subline": "Návnadové heslo otevře falešný trezor"},
        {"headline": "SecretSnap Pro", "subline": "7 dní zdarma · Záloha · Plná bezpečnost"},
    ],
    "hr": [
        {"headline": "Vaš privatni trezor", "subline": "Šifrirano na uređaju. Nikad u oblaku."},
        {"headline": "Snimajte i organizirajte", "subline": "Fotke, video i glasovne bilješke u aplikaciji"},
        {"headline": "Upozorenja na upad", "subline": "Kriva lozinka? Zabilježimo — i fotografiramo."},
        {"headline": "Način maskiranja", "subline": "Mamac lozinka otvara lažni trezor"},
        {"headline": "SecretSnap Pro", "subline": "7 dana besplatno · Backup · Puna sigurnost"},
    ],
    "ro": [
        {"headline": "Seiful tău privat", "subline": "Criptat pe dispozitiv. Niciodată în cloud."},
        {"headline": "Capturează și organizează", "subline": "Foto, video și note vocale în aplicație"},
        {"headline": "Alerte de intruziune", "subline": "Parolă greșită? Înregistrăm — și fotografiem."},
        {"headline": "Mod deghizare", "subline": "Parola momeală deschide seif fals"},
        {"headline": "SecretSnap Pro", "subline": "7 zile gratuit · Backup · Securitate completă"},
    ],
    "sv": [
        {"headline": "Ditt privata valv", "subline": "Krypterat på enheten. Aldrig i molnet."},
        {"headline": "Fånga och organisera", "subline": "Foton, video och röstanteckningar i appen"},
        {"headline": "Intrångslarm", "subline": "Fel lösenord? Vi loggar — och tar ett foto."},
        {"headline": "Maskeringsläge", "subline": "Locklösenord öppnar falskt valv"},
        {"headline": "SecretSnap Pro", "subline": "7 dagar gratis · Backup · Full säkerhet"},
    ],
    "sk": [
        {"headline": "Váš súkromný trezor", "subline": "Zašifrované v zariadení. Nikdy v cloude."},
        {"headline": "Nahrávajte a organizujte", "subline": "Fotky, video a hlasové poznámky v aplikácii"},
        {"headline": "Upozornenia na vniknutie", "subline": "Zlé heslo? Zaznamenáme — a odfotíme."},
        {"headline": "Maskovací režim", "subline": "Návnadové heslo otvorí falošný trezor"},
        {"headline": "SecretSnap Pro", "subline": "7 dní zadarmo · Záloha · Plná bezpečnosť"},
    ],
    "sl": [
        {"headline": "Vaš zasebni trezor", "subline": "Šifrirano v napravi. Nikoli v oblaku."},
        {"headline": "Snemajte in organizirajte", "subline": "Fotografije, video in glasovne opombe v aplikaciji"},
        {"headline": "Opozorila o vdoru", "subline": "Napačno geslo? Zabeležimo — in posnamemo."},
        {"headline": "Način maskiranja", "subline": "Vaba geslo odpre lažni trezor"},
        {"headline": "SecretSnap Pro", "subline": "7 dni brezplačno · Backup · Popolna varnost"},
    ],
    "uk": [
        {"headline": "Ваше приватне сховище", "subline": "Зашифровано на пристрої. Ніколи в хмарі."},
        {"headline": "Знімайте та організовуйте", "subline": "Фото, відео та голосові нотатки в додатку"},
        {"headline": "Сповіщення про вторгнення", "subline": "Невірний пароль? Фіксуємо — і фото."},
        {"headline": "Режим маскування", "subline": "Приманка-пароль відкриває фальшиве сховище"},
        {"headline": "SecretSnap Pro", "subline": "7 днів безкоштовно · Backup · Повна безпека"},
    ],
    "el": [
        {"headline": "Το ιδιωτικό σας θησαυροφυλάκιο", "subline": "Κρυπτογραφημένο στη συσκευή. Ποτέ στο cloud."},
        {"headline": "Λήψη & οργάνωση", "subline": "Φωτογραφίες, βίντεο και φωνητικές σημειώσεις στην εφαρμογή"},
        {"headline": "Ειδοποιήσεις εισβολής", "subline": "Λάθος κωδικός; Καταγράφουμε — και φωτογραφία."},
        {"headline": "Λειτουργία μεταμφίεσης", "subline": "Κωδικός-δόλωμα ανοίγει ψεύτικο θησαυροφυλάκιο"},
        {"headline": "SecretSnap Pro", "subline": "7 ημέρες δωρεάν · Backup · Πλήρης ασφάλεια"},
    ],
    "hu": [
        {"headline": "Az Ön privát tárolója", "subline": "Titkosítva az eszközön. Soha a felhőben."},
        {"headline": "Rögzítés és rendezés", "subline": "Fotók, videók és hangjegyzetek az appban"},
        {"headline": "Behatolás riasztások", "subline": "Rossz jelszó? Naplózzuk — és fotózunk."},
        {"headline": "Álcázás mód", "subline": "Csalétek jelszó hamis tárolót nyit"},
        {"headline": "SecretSnap Pro", "subline": "7 nap ingyen · Backup · Teljes biztonság"},
    ],
    "da": [
        {"headline": "Din private boks", "subline": "Krypteret på enheden. Aldrig i skyen."},
        {"headline": "Optag og organiser", "subline": "Fotos, video og stemmememoer i appen"},
        {"headline": "Indbrudsalarmer", "subline": "Forkert adgangskode? Vi logger — og tager foto."},
        {"headline": "Forklædningstilstand", "subline": "Lokke-adgangskode åbner falsk boks"},
        {"headline": "SecretSnap Pro", "subline": "7 dage gratis · Backup · Fuld sikkerhed"},
    ],
    "fi": [
        {"headline": "Yksityinen holvisi", "subline": "Salattu laitteessa. Ei koskaan pilveen."},
        {"headline": "Kuvaa ja järjestä", "subline": "Valokuvat, videot ja äänimuistiot sovelluksessa"},
        {"headline": "Murtohälytykset", "subline": "Väärä salasana? Kirjaamme — ja otamme kuvan."},
        {"headline": "Naamiointitila", "subline": "Houkutteleva salasana avaa väärennetyn holvin"},
        {"headline": "SecretSnap Pro", "subline": "7 päivää ilmaiseksi · Backup · Täysi turvallisuus"},
    ],
    "nb": [
        {"headline": "Din private boks", "subline": "Kryptert på enheten. Aldri i skyen."},
        {"headline": "Ta og organiser", "subline": "Bilder, video og talemeldinger i appen"},
        {"headline": "Innbruddsalarmer", "subline": "Feil passord? Vi logger — og tar bilde."},
        {"headline": "Forkledningsmodus", "subline": "Lokke-passord åpner falsk boks"},
        {"headline": "SecretSnap Pro", "subline": "7 dager gratis · Backup · Full sikkerhet"},
    ],
    "ca": [
        {"headline": "La teva caixa forta privada", "subline": "Xifrat al dispositiu. Mai al núvol."},
        {"headline": "Captura i organitza", "subline": "Fotos, vídeos i notes de veu a l'app"},
        {"headline": "Alertes d'intrusió", "subline": "Contrasenya incorrecta? Registrem — i foto."},
        {"headline": "Mode disfressa", "subline": "Contrasenya engany obre caixa forta falsa"},
        {"headline": "SecretSnap Pro", "subline": "7 dies gratis · Backup · Seguretat completa"},
    ],
    "tr": [
        {"headline": "Özel Kasanız", "subline": "Cihazda şifreli. Asla bulutta değil."},
        {"headline": "Çek ve düzenle", "subline": "Uygulamada fotoğraf, video ve ses notları"},
        {"headline": "İzinsiz Giriş Uyarıları", "subline": "Yanlış şifre? Kaydederiz — ve fotoğraf çekeriz."},
        {"headline": "Kamuflaj Modu", "subline": "Yem şifre sahte kasayı açar"},
        {"headline": "SecretSnap Pro", "subline": "7 gün ücretsiz · Yedek · Tam güvenlik"},
    ],
    "ms": [
        {"headline": "Peti Sulit Peribadi Anda", "subline": "Disulitkan di peranti. Tiada di awan."},
        {"headline": "Tangkap & susun", "subline": "Foto, video & memo suara dalam app"},
        {"headline": "Amaran Pencerobohan", "subline": "Kata laluan salah? Kami log — dan ambil foto."},
        {"headline": "Mod Penyamaran", "subline": "Kata laluan umpan buka peti palsu"},
        {"headline": "SecretSnap Pro", "subline": "7 hari percuma · Sandaran · Keselamatan penuh"},
    ],
    "id": [
        {"headline": "Brankas Privat Anda", "subline": "Terenkripsi di perangkat. Tidak pernah di cloud."},
        {"headline": "Ambil & atur", "subline": "Foto, video & memo suara di app"},
        {"headline": "Peringatan Intrusi", "subline": "Kata sandi salah? Kami catat — dan ambil foto."},
        {"headline": "Mode Kamuflase", "subline": "Kata sandi umpan buka brankas palsu"},
        {"headline": "SecretSnap Pro", "subline": "7 hari gratis · Cadangan · Keamanan penuh"},
    ],
}
