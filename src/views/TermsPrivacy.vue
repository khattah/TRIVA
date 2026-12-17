<script setup>
import { RouterLink } from 'vue-router'
</script>

<template>
  <main class="legal-page" dir="rtl">
    <header>
      <RouterLink to="/" class="brand">TRIVA</RouterLink>
      <RouterLink to="/register">إنشاء حساب</RouterLink>
    </header>
    <article class="document">
      <span class="draft-label">مسودة للمراجعة القانونية — ليست نسخة نهائية</span>
      <h1>الشروط وسياسة الخصوصية</h1>
      <p class="lead">
        توضح هذه الصفحة المبادئ العامة لطلبات شراء أجهزة TRIVA. يجب استكمال البيانات القانونية والتعاقدية
        ومراجعتها واعتمادها من مختص قانوني في كل سوق قبل فتح التسجيل أو قبول أي دفعة.
      </p>

      <h2>1. نطاق الخدمة</h2>
      <p>
        يتيح موقع TRIVA استعراض موديلات الأجهزة وإرسال طلب غير ملزم للحصول على عرض سعر.
        إرسال الطلب لا يعد عقد بيع ولا يضمن توفر الجهاز أو تثبيت السعر.
      </p>

      <h2>2. عرض السعر والسداد</h2>
      <p>
        يجب أن يوضح عرض السعر الموديل والسعة واللون والتوفر والسعر الإجمالي والعملة والدفعة الأولى
        والرصيد المتبقي وعدد الأقساط وتكرارها وتواريخ الاستحقاق وأي رسوم أو شروط تسليم.
        لا يصبح أي جدول أقساط ملزماً إلا بعد مراجعة اتفاقية مكتوبة وتوقيعها من الأطراف.
      </p>
      <p>
        لا يقوم طلب عرض السعر وحده بتحصيل أي مبلغ. ولا يجوز تسجيل دفعة على أنها مؤكدة إلا بعد التحقق
        من وصولها من خلال كشف البنك أو إشعار موثوق من مزود الدفع.
      </p>

      <h2>3. البيانات التي يقدمها العميل</h2>
      <p>
        قد يجمع TRIVA الاسم والبريد الإلكتروني ورقم الهاتف ومعلومات الجهاز المطلوب وطلبات الأسعار
        وسجلات الطلبات والمدفوعات اللازمة لتشغيل الحساب ومتابعة الطلب وخدمة العميل.
      </p>
      <p>
        يجب تحديد الجهة القانونية المسؤولة عن البيانات، وعنوانها ووسائل التواصل معها، ومكان تخزين البيانات،
        ومدد الاحتفاظ، وحقوق الوصول والتصحيح والحذف، وآلية تقديم الشكاوى في النسخة النهائية قبل التسجيل العام.
      </p>

      <h2>4. الحساب والأمان</h2>
      <p>
        يتحمل صاحب الحساب مسؤولية المحافظة على بيانات الدخول وإبلاغ TRIVA عند الاشتباه في استخدام غير مصرح به.
        يجب استخدام حساب العميل لعرض بياناته فقط، وتخضع صلاحيات الوصول لسياسات حماية قاعدة البيانات.
      </p>

      <h2>5. الإلغاء والاسترداد والتسليم</h2>
      <p>
        يجب تحديد قواعد إلغاء الطلب والعقد والاسترداد والتأخير والتسليم والضمان والصيانة والعيوب
        في الاتفاقية النهائية، وفق قوانين حماية المستهلك المعمول بها في سوق البيع.
      </p>

      <h2>6. نماذج الإحالة والتسويق</h2>
      <p>
        لا تتضمن هذه النسخة مكافآت مرتبطة باستقدام مشترين أو تنظيمهم في مجموعات إحالة.
        لا تتم إضافة أي حافز إحالة أو تسويق شبكي قبل مراجعة قانونية مكتوبة لكل سوق مستهدف.
      </p>

      <h2>7. استكمال النسخة النهائية</h2>
      <p>
        يجب أن تستكمل الإدارة اسم الكيان القانوني ورقم التسجيل والعنوان ووسيلة الاتصال الرسمية
        وأحكام الضمان والاسترجاع والدفع والتوصيل، ثم تحصل على مراجعة قانونية قبل تفعيل التسجيل العام أو المدفوعات.
      </p>

      <div class="actions">
        <RouterLink to="/" class="button secondary">العودة إلى الموقع</RouterLink>
        <RouterLink to="/register" class="button">العودة إلى التسجيل</RouterLink>
      </div>
    </article>
    <footer>TRIVA · مسودة للمراجعة والاعتماد قبل الاستخدام العام</footer>
  </main>
</template>

<style scoped>
.legal-page{min-height:100vh;background:#f5f6fa;color:#17243b}
header{height:76px;padding:0 7%;display:flex;justify-content:space-between;align-items:center;background:#fff;border-bottom:1px solid #e6eaf0}
header a{color:#344054;font-size:13px;font-weight:800}.brand{font-size:26px;letter-spacing:2px;color:#e87924}
.document{width:min(860px,92%);margin:42px auto;padding:36px;background:#fff;border:1px solid #e6eaf0;border-radius:16px;box-shadow:0 8px 30px #17243b0b}
.draft-label{display:inline-block;padding:8px 12px;border-radius:18px;background:#fff3df;color:#895b16;font-size:11px;font-weight:900}
h1{margin:16px 0;font-size:32px}h2{margin:28px 0 9px;font-size:18px;color:#17243b}
p{color:#5e6b80;font-size:14px;line-height:2}
.lead{padding-bottom:18px;border-bottom:1px solid #edf0f4}
.actions{display:flex;flex-wrap:wrap;gap:12px;margin-top:34px}
.button{padding:12px 20px;border-radius:9px;background:#e87924;color:white;font-size:13px;font-weight:900}
.button.secondary{background:#17243b}
footer{text-align:center;padding:22px;color:#8992a2;font-size:12px}
@media(max-width:560px){.document{padding:22px;margin:25px auto}h1{font-size:25px}header{padding:0 5%}}
</style>
