class AppStrings {
  final bool isArabic;

  const AppStrings(this.isArabic);

  String _t(String en, String ar) => isArabic ? ar : en;

  // Navigation
  String get navHome => _t('Home', 'الرئيسية');
  String get navShop => _t('Shop', 'المتجر');
  String get navCart => _t('Cart', 'السلة');
  String get navWishlist => _t('Wishlist', 'المفضلة');
  String get navAccount => _t('Account', 'حسابي');

  // Common
  String get shopNow => _t('SHOP NOW', 'تسوق الآن');
  String get viewAll => _t('View All', 'عرض الكل');
  String get retry => _t('Retry', 'إعادة المحاولة');
  String get loading => _t('Loading...', 'جاري التحميل...');
  String get searchHint => _t('Search men, women, accessories...', 'ابحث عن ملابس رجالية، نسائية، إكسسوارات...');
  String get all => _t('All', 'الكل');
  String get sale => _t('SALE', 'تخفيض');
  String get inStock => _t('In Stock', 'متوفر');
  String get outOfStock => _t('Out of Stock', 'غير متوفر');
  String get apply => _t('Apply', 'تطبيق');
  String get remove => _t('Remove', 'إزالة');
  String get close => _t('Close', 'إغلاق');
  String get cancel => _t('Cancel', 'إلغاء');
  String get language => _t('Language', 'اللغة');
  String get switchLangLabel => _t('العربية', 'English');

  // Home
  String get qatarBadge => _t('QATAR • FAST DELIVERY', 'قطر • توصيل سريع');
  String get heroTitle => _t('Timeless Style\nDelivered in Qatar', 'أناقة خالدة\nتوصيل داخل قطر');
  String get heroSubtitle => _t(
        "Men's, Women's Fashion & Accessories with Cash on Delivery & local card payments.",
        'أزياء رجالية ونسائية وإكسسوارات مع الدفع عند الاستلام والدفع المحلي.',
      );
  String get shopByCategory => _t('Shop by Collection', 'تسوق حسب المجموعة');
  String get featuredProducts => _t('Featured Styles', 'أبرز التصاميم');
  String get onSaleNow => _t('Special Offers', 'عروض خاصة');
  String get codTitle => _t('Cash on Delivery', 'الدفع عند الاستلام');
  String get codSub => _t('All across Qatar', 'في جميع أنحاء قطر');
  String get genuineTitle => _t('Registered Store', 'متجر مسجل');
  String get genuineSub => _t('CR No. 252448', 'سجل تجاري 252448');
  String get supportTitle => _t('WhatsApp Support', 'دعم واتساب');
  String get supportSub => _t('+974 50502165', '+974 50502165');

  // Shop
  String get sortBy => _t('Sort', 'ترتيب');
  String get sortNewest => _t('Newest', 'الأحدث');
  String get sortPriceLow => _t('Price: Low to High', 'السعر: من الأقل للأعلى');
  String get sortPriceHigh => _t('Price: High to Low', 'السعر: من الأعلى للأقل');
  String get sortPopular => _t('Popular', 'الأكثر مبيعاً');
  String get noProducts => _t('No products found', 'لم يتم العثور على منتجات');
  String get noProductsSub => _t(
        'Try a different search or category filter.',
        'جرّب بحثاً آخر أو فئة مختلفة.',
      );
  String get saleOnly => _t('On Sale', 'العروض فقط');

  // Product detail
  String get description => _t('Description', 'الوصف');
  String get deliveryInfo => _t('Delivery & Payment', 'التوصيل والدفع');
  String get deliveryInfoBody => _t(
        'Standard delivery across Doha and Qatar. Pay with Cash on Delivery, or online card/NAPS once enabled on nephubfashion.qa.',
        'توصيل قياسي في الدوحة وجميع مناطق قطر. الدفع عند الاستلام أو بالبطاقة المحلية/NAPS.',
      );
  String get selectOption => _t('Select', 'اختر');
  String get selectAllOptions => _t('Please select all product options first.', 'يرجى اختيار جميع الخيارات أولاً.');
  String get addToCart => _t('Add to Cart', 'أضف إلى السلة');
  String get addedToCart => _t('Added to cart', 'تمت الإضافة إلى السلة');
  String get orderViaWhatsApp => _t('Order via WhatsApp', 'اطلب عبر واتساب');
  String get viewCart => _t('View Cart', 'عرض السلة');
  String get sku => _t('SKU', 'رمز المنتج');

  // Cart
  String get cartEmpty => _t('Your cart is empty', 'سلة التسوق فارغة');
  String get cartEmptySub => _t(
        "Explore Men's, Women's & Accessories collections.",
        'اكتشف تشكيلات الرجال والنساء والإكسسوارات.',
      );
  String get couponHint => _t('Enter coupon code', 'أدخل رمز الخصم');
  String get couponApplied => _t('Coupon applied', 'تم تطبيق رمز الخصم');
  String get subtotal => _t('Subtotal', 'المجموع الفرعي');
  String get discount => _t('Discount', 'الخصم');
  String get shipping => _t('Shipping', 'التوصيل');
  String get free => _t('Free', 'مجاني');
  String get total => _t('Total', 'الإجمالي');
  String get proceedCheckout => _t('Proceed to Checkout', 'إتمام الطلب');

  // Checkout
  String get checkout => _t('Checkout', 'إتمام الطلب');
  String get deliveryAddress => _t('Qatar Delivery Address', 'عنوان التوصيل في قطر');
  String get firstName => _t('First Name', 'الاسم الأول');
  String get lastName => _t('Last Name', 'اسم العائلة');
  String get phone => _t('Phone / WhatsApp (+974)', 'رقم الهاتف / واتساب (+974)');
  String get email => _t('Email Address', 'البريد الإلكتروني');
  String get cityArea => _t('City / Municipality', 'المدينة / البلدية');
  String get addressLine => _t('Zone / Street / Building / Villa', 'المنطقة / الشارع / المبنى / الفيلا');
  String get orderNotes => _t('Delivery Notes (optional)', 'ملاحظات التوصيل (اختياري)');
  String get paymentMethod => _t('Payment Method', 'طريقة الدفع');
  String get codOption => _t('Cash on Delivery', 'الدفع عند الاستلام');
  String get codOptionDesc => _t(
        'Place your order now & pay in QAR when your parcel arrives.',
        'أكمل طلبك الآن وادفع نقداً بالريال القطري عند الاستلام.',
      );
  String get onlineOption => _t('Online Card / NAPS / Apple Pay', 'بطاقة إلكترونية / NAPS / Apple Pay');
  String get onlineOptionDesc => _t(
        'Opens secure nephubfashion.qa checkout for Qatar local gateways (SADAD / SkipCash / Dibsy / MyFatoorah).',
        'يفتح صفحة الدفع الآمنة على nephubfashion.qa للبطاقات المحلية في قطر.',
      );
  String get placeOrder => _t('Place Order', 'تأكيد الطلب');
  String get continueSecureCheckout => _t('Continue to Secure Checkout', 'المتابعة للدفع الآمن');
  String get requiredField => _t('Required', 'مطلوب');
  String get invalidEmail => _t('Enter a valid email', 'أدخل بريداً إلكترونياً صحيحاً');

  // Order success
  String get orderConfirmed => _t('Order Confirmed!', 'تم تأكيد طلبك!');
  String get orderConfirmedSub => _t(
        'Thank you for shopping with NepHub Fashion. A confirmation email has been sent to you.',
        'شكراً لتسوقك من NepHub Fashion. تم إرسال رسالة تأكيد إلى بريدك الإلكتروني.',
      );
  String get orderNumber => _t('Order Number', 'رقم الطلب');
  String get continueShopping => _t('Continue Shopping', 'متابعة التسوق');
  String get viewOrders => _t('View My Orders', 'عرض طلباتي');

  // Wishlist
  String get wishlistEmpty => _t('No saved items yet', 'لا توجد منتجات في المفضلة');
  String get wishlistEmptySub => _t(
        'Tap the heart icon on any style to save it for later.',
        'اضغط على أيقونة القلب لحفظ المنتجات التي تعجبك.',
      );

  // Account
  String get myAccountWeb => _t('Sign In / Register', 'تسجيل الدخول / إنشاء حساب');
  String get myAccountWebSub => _t(
        'Access your nephubfashion.qa account & website orders',
        'الوصول إلى حسابك وطلبات الموقع على nephubfashion.qa',
      );
  String get signedInBadge => _t('SIGNED IN', 'تم تسجيل الدخول');
  String get helloUser => _t('Hello', 'مرحباً');
  String get manageAccountSub => _t(
        'Synced with nephubfashion.qa • View orders, addresses & details',
        'متزامن مع nephubfashion.qa • عرض الطلبات والعناوين والتفاصيل',
      );
  String get openMyAccount => _t('My Account & Orders', 'حسابي وطلباتي');
  String get logOut => _t('Log Out', 'تسجيل الخروج');
  String get loggedOutMsg => _t('Signed out successfully', 'تم تسجيل الخروج بنجاح');
  String get welcomeBack => _t('Welcome back', 'مرحباً بعودتك');
  String get signIn => _t('Sign In', 'تسجيل الدخول');
  String get loginSubtitle => _t(
        'Sign in with your nephubfashion.qa account',
        'سجّل الدخول باستخدام حسابك في nephubfashion.qa',
      );
  String get usernameOrEmail => _t('Username or Email', 'اسم المستخدم أو البريد الإلكتروني');
  String get password => _t('Password', 'كلمة المرور');
  String get forgotPassword => _t('Forgot Password?', 'هل نسيت كلمة المرور؟');
  String get createAccount => _t('Create New Account', 'إنشاء حساب جديد');
  String get noAccountYet => _t("Don't have an account?", 'ليس لديك حساب؟');
  String get registerTitle => _t('Create Account', 'إنشاء حساب');
  String get registerSubtitle => _t(
        'Join NepHub Fashion for fast Qatar checkout & order updates',
        'انضم إلى NepHub Fashion لتسوق أسرع ومتابعة الطلبات في قطر',
      );
  String get username => _t('Username', 'اسم المستخدم');
  String get emailLabel => _t('Email Address', 'البريد الإلكتروني');
  String get confirmPassword => _t('Confirm Password', 'تأكيد كلمة المرور');
  String get passwordTooShort => _t('Minimum 6 characters', '6 أحرف على الأقل');
  String get passwordsMismatch => _t('Passwords do not match', 'كلمات المرور غير متطابقة');
  String get alreadyHaveAccount => _t('Already have an account?', 'لديك حساب بالفعل؟');
  String get resetPasswordTitle => _t('Reset Password', 'إعادة تعيين كلمة المرور');
  String get resetPasswordSubtitle => _t(
        'Enter your registered username or email and we will send you a password reset link.',
        'أدخل اسم المستخدم أو البريد الإلكتروني وسنرسل لك رابط إعادة تعيين كلمة المرور.',
      );
  String get sendResetLink => _t('Send Reset Link', 'إرسال رابط الاستعادة');
  String get resetLinkSentTitle => _t('Check Your Email', 'تحقق من بريدك الإلكتروني');
  String get resetLinkSentBody => _t(
        'If an account matches, a password reset link has been sent. Please check your inbox and spam folder.',
        'إذا كان الحساب مسجلاً فقد تم إرسال رابط إعادة تعيين كلمة المرور. يرجى التحقق من البريد الوارد أو الرسائل غير المرغوب فيها.',
      );
  String get backToLogin => _t('Back to Sign In', 'العودة لتسجيل الدخول');
  String get profileTab => _t('Profile', 'الملف');
  String get ordersTab => _t('Orders', 'الطلبات');
  String get addressTab => _t('Address', 'العنوان');
  String get saveAddress => _t('Save Address', 'حفظ العنوان');
  String get addressSaved => _t('Delivery address saved', 'تم حفظ عنوان التوصيل');
  String get navWhatsApp => _t('WhatsApp', 'واتساب');
  String get viewWebsiteOrders => _t('View Website Orders', 'عرض طلبات الموقع');
  String get trackDelivery => _t('Track Delivery', 'تتبع التوصيل');
  String get refreshStatus => _t('Refresh Status', 'تحديث الحالة');
  String get statusUpdated => _t('Order status updated', 'تم تحديث حالة الطلب');
  String get statusUpToDate => _t('Status is up to date', 'الحالة محدّثة');
  String get stepPlaced => _t('Order Placed', 'تم استلام الطلب');
  String get stepPlacedSub => _t('We received your order at NepHub Fashion.', 'تم استلام طلبك لدى NepHub Fashion.');
  String get stepProcessing => _t('Preparing Order', 'جاري تجهيز الطلب');
  String get stepProcessingSub => _t('Your items are being packed in Doha.', 'يتم تجهيز وتغليف طلبك في الدوحة.');
  String get stepOutForDelivery => _t('Out for Delivery', 'خرج للتوصيل');
  String get stepOutForDeliverySub => _t('Our rider is heading to your Qatar address.', 'المندوب في طريقه إلى عنوانك في قطر.');
  String get stepDelivered => _t('Delivered / Completed', 'تم التسليم / مكتمل');
  String get stepDeliveredSub => _t('Thank you for shopping with NepHub Fashion!', 'شكراً لتسوقك مع NepHub Fashion!');
  String get orderCancelledTitle => _t('Order Closed / Cancelled', 'الطلب ملغي / مغلق');
  String get orderKeyLabel => _t('Order Key (for older orders)', 'مفتاح الطلب (للطلبات السابقة)');
  String get orderKeyHint => _t('wc_order_...', 'wc_order_...');
  String get legacyOrderNote => _t(
        'This order was placed before live tracking was enabled. Paste the Order Key from your confirmation email, or tap WhatsApp below for live delivery updates.',
        'تم تقديم هذا الطلب قبل تفعيل التتبع المباشر. أدخل مفتاح الطلب من رسالة التأكيد أو تواصل عبر واتساب أدناه.',
      );
  String get trackViaWhatsApp => _t('Ask Delivery Status on WhatsApp', 'استفسر عن حالة التوصيل عبر واتساب');
  String get orderItems => _t('Order Items', 'المنتجات');
  String get newArrival => _t('NEW ARRIVAL', 'وصل حديثاً');
  String get lastUpdated => _t('Last updated', 'آخر تحديث');
  String get myOrders => _t('My App Orders', 'طلباتي عبر التطبيق');
  String get noOrdersYet => _t('No orders placed yet', 'لا توجد طلبات حتى الآن');
  String get noOrdersSub => _t(
        'Orders placed from this app will appear here automatically.',
        'ستظهر الطلبات المقدمة عبر التطبيق هنا تلقائياً.',
      );
  String get storePolicies => _t('Store Policies & Info', 'سياسات المتجر والمعلومات');
  String get privacyPolicy => _t('Privacy Policy', 'سياسة الخصوصية');
  String get termsConditions => _t('Terms & Conditions', 'الشروط والأحكام');
  String get returnPolicy => _t('Exchange, Return & Refund', 'الاستبدال والاسترجاع');
  String get deliveryPolicy => _t('Delivery & Payment Policy', 'سياسة التوصيل والدفع');
  String get aboutUs => _t('About NepHub Fashion', 'عن NepHub Fashion');
  String get contactSupport => _t('Contact & Support', 'التواصل والدعم');
  String get chatWhatsApp => _t('Chat on WhatsApp', 'تواصل عبر واتساب');
  String get callStore => _t('Call Store', 'اتصل بالمتجر');
  String get emailStore => _t('Email Support', 'مراسلة عبر البريد');
}
