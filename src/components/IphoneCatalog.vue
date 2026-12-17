<script setup>
import { computed, ref } from 'vue'
import { RouterLink } from 'vue-router'

const models = [
  { id: 'standard', name: 'iPhone 16', arabic: 'آيفون 16' },
  { id: 'pro', name: 'iPhone 16 Pro', arabic: 'آيفون 16 برو' },
  { id: 'max', name: 'iPhone 16 Pro Max', arabic: 'آيفون 16 برو ماكس' },
]

const colors = [
  { id: 'blue', name: 'أزرق فاتح', value: 'Light Blue', hex: '#8db9e9' },
  { id: 'black', name: 'أسود', value: 'Black', hex: '#24262b' },
  { id: 'silver', name: 'فضي', value: 'Silver', hex: '#d8dde2' },
  { id: 'burgundy', name: 'عنابي', value: 'Burgundy', hex: '#64283d' },
]

const priceList = {
  '256': { official: 594.300, retail: 600.830 },
  '512': { official: 685.650, retail: 693.520 },
  '1024': { official: 868.350, retail: 879.330 },
  '2048': { official: 1142.400, retail: 1157.830 },
}

const selectedModel = ref('max')
const selectedStorage = ref('256')
const selectedColor = ref('burgundy')
const priceType = ref('retail')

const activeModel = computed(() => models.find((model) => model.id === selectedModel.value))
const selectedPrices = computed(() => priceList[selectedStorage.value] ?? null)
const displayedPrice = computed(() => {
  if (!selectedPrices.value) return null
  return selectedPrices.value[priceType.value]
})
const storageLabel = (storage) => storage === '1024' ? '1 تيرابايت' : storage === '2048' ? '2 تيرابايت' : `${storage} جيجابايت`
const formatPrice = (amount) => amount.toLocaleString('en-OM', {
  minimumFractionDigits: 3,
  maximumFractionDigits: 3,
})
</script>

<template>
  <section id="iphone-catalog" class="iphone-catalog" dir="rtl" aria-labelledby="iphone-catalog-title">
    <div class="catalog-heading">
      <span class="catalog-eyebrow">كتالوج الأجهزة</span>
      <h2 id="iphone-catalog-title">اختر جهاز iPhone 16 ومواصفاته</h2>
      <p>اختر الموديل واللون والسعة لمراجعة الأسعار المتوفرة لدينا.</p>
    </div>

    <div class="catalog-panel">
      <div class="model-switch" role="group" aria-label="اختيار موديل الهاتف">
        <button
          v-for="model in models"
          :key="model.id"
          type="button"
          :class="{ selected: selectedModel === model.id }"
          @click="selectedModel = model.id"
        >
          {{ model.arabic }}
        </button>
      </div>

      <div class="catalog-product">
        <div class="product-visual" :class="`tone-${selectedColor}`" aria-hidden="true">
          <div class="phone-back">
            <div class="camera-island">
              <span></span><span></span><span></span>
              <i></i><b></b>
            </div>
            <div class="apple-mark">●</div>
          </div>
          <div class="phone-front">
            <div class="dynamic-island"></div>
            <div class="screen-art"></div>
          </div>
        </div>

        <div class="product-options">
          <div class="product-title-row">
            <div>
              <h3>{{ activeModel.arabic }}</h3>
              <p class="product-subtitle">{{ activeModel.name }}</p>
            </div>
            <span v-if="selectedModel === 'max'" class="data-tag">بيانات سعر مرفقة</span>
            <span v-else class="data-tag pending">بانتظار السعر</span>
          </div>

          <div class="option-group">
            <span class="option-label">اللون المتوفر في الصور</span>
            <div class="color-options">
              <button
                v-for="color in colors"
                :key="color.id"
                type="button"
                class="color-option"
                :class="{ chosen: selectedColor === color.id }"
                :aria-label="color.name"
                :aria-pressed="selectedColor === color.id"
                @click="selectedColor = color.id"
              >
                <span class="color-dot" :style="{ backgroundColor: color.hex }"></span>
                <span>{{ color.name }}</span>
              </button>
            </div>
          </div>

          <div class="option-group">
            <label class="option-label" for="iphone-storage">السعة التخزينية</label>
            <select id="iphone-storage" v-model="selectedStorage" class="storage-select">
              <option value="256">256 جيجابايت</option>
              <option value="512">512 جيجابايت</option>
              <option value="1024">1 تيرابايت</option>
              <option value="2048">2 تيرابايت</option>
            </select>
          </div>

          <template v-if="selectedModel === 'max'">
            <div class="spec-strip">
              <div><strong>6.9 بوصة</strong><span>حجم الشاشة المذكور</span></div>
              <div><strong>حتى 45 ساعة</strong><span>تشغيل الفيديو المذكور</span></div>
            </div>

            <div class="price-toggle" role="group" aria-label="نوع السعر">
              <button type="button" :class="{ selected: priceType === 'official' }" @click="priceType = 'official'">
                السعر الرسمي
              </button>
              <button type="button" :class="{ selected: priceType === 'retail' }" @click="priceType = 'retail'">
                سعر المتاجر
              </button>
            </div>

            <div class="selected-price">
              <div>
                <span>{{ priceType === 'official' ? 'السعر الرسمي للقطعة' : 'سعر المتاجر للقطعة' }}</span>
                <strong>{{ formatPrice(displayedPrice) }} <small>ر.ع.</small></strong>
                <em>للسعة {{ storageLabel(selectedStorage) }}</em>
              </div>
              <span class="price-caption">سعر قطعة واحدة وفق المعلومات المرسلة</span>
            </div>

            <div class="price-table-wrap">
              <table class="price-table">
                <thead>
                  <tr><th>السعة</th><th>السعر الرسمي</th><th>سعر المتاجر</th></tr>
                </thead>
                <tbody>
                  <tr v-for="(prices, storage) in priceList" :key="storage" :class="{ active: selectedStorage === storage }">
                    <th>{{ storageLabel(storage) }}</th>
                    <td>{{ formatPrice(prices.official) }} ر.ع.</td>
                    <td>{{ formatPrice(prices.retail) }} ر.ع.</td>
                  </tr>
                </tbody>
              </table>
            </div>
            <p class="bulk-note">
              <strong>طلبات الكميات:</strong>
              الأسعار المعروضة للقطعة الواحدة. أسعار الجملة أو الكميات تختلف وتحتاج إلى عرض سعر مستقل من المورد.
            </p>
          </template>

          <div v-else class="missing-price">
            <strong>
              {{ selectedModel === 'pro' ? 'أسعار iPhone 16 Pro غير متوفرة بعد.' : 'أسعار iPhone 16 غير متوفرة بعد.' }}
            </strong>
            <p>
              يمكنك اختيار اللون والسعة. لم نستلم جدول الأسعار المعتمد لهذا الموديل،
              لذلك لن نعرض سعراً تقديرياً أو غير مؤكد.
            </p>
          </div>

          <RouterLink
            class="quote-button"
            :to="{
              name: 'PurchaseRequest',
              query: {
                model: activeModel.name,
                storage: selectedStorage,
                color: colors.find((item) => item.id === selectedColor)?.value || 'Burgundy'
              }
            }"
          >
            اطلب عرض سعر لهذا الجهاز
          </RouterLink>

          <p class="source-note">
            ملاحظة: الأسعار والمواصفات المعروضة هنا من الصور والمعلومات التي زودتنا بها، ولم يتم التحقق منها بشكل مستقل لدى الوكيل.
          </p>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.iphone-catalog {
  --catalog-ink: #111c35;
  --catalog-accent: #d7a54a;
  padding: 64px 4%;
  background: #f7f8fb;
  color: var(--catalog-ink);
}
.catalog-heading { text-align: center; margin: 0 auto 28px; }
.catalog-eyebrow {
  display: inline-block; padding: 6px 15px; border-radius: 30px;
  color: #8a6424; background: #f6ead0; font-size: 12px; font-weight: 800;
}
.catalog-heading h2 { margin: 12px 0 7px; font-size: clamp(23px, 3vw, 32px); font-weight: 900; }
.catalog-heading p { color: #687286; font-size: 14px; }
.catalog-panel {
  max-width: 1120px; margin: auto; padding: 26px;
  border: 1px solid #e5e8ef; border-radius: 22px; background: #fff;
  box-shadow: 0 12px 35px #15213c0c;
}
.model-switch, .price-toggle { display: flex; flex-wrap: wrap; gap: 9px; }
.model-switch { justify-content: center; margin-bottom: 28px; }
.model-switch button, .price-toggle button {
  border: 1px solid #d9deea; border-radius: 10px; padding: 10px 17px;
  background: #fff; color: #303b52; font: inherit; font-weight: 800; cursor: pointer;
}
.model-switch button.selected, .price-toggle button.selected {
  border-color: var(--catalog-ink); background: var(--catalog-ink); color: white;
}
.catalog-product { display: grid; grid-template-columns: minmax(220px, .75fr) 1.25fr; gap: 34px; align-items: start; }
.product-visual {
  min-height: 350px; border-radius: 18px; position: relative; overflow: hidden;
  display: flex; justify-content: center; align-items: center; gap: 12px;
  background: linear-gradient(145deg, #f2f3f7, #e5e8ef);
}
.phone-back, .phone-front {
  width: 118px; height: 250px; position: relative; border-radius: 25px;
  border: 5px solid #292b34; box-shadow: 0 18px 30px #12182732;
}
.phone-back { transform: rotate(-7deg); background: var(--phone-tone, #64283d); }
.phone-front { transform: rotate(6deg); background: #181a24; overflow: hidden; }
.tone-blue { --phone-tone: #8db9e9; }
.tone-black { --phone-tone: #24262b; }
.tone-silver { --phone-tone: #d8dde2; }
.tone-burgundy { --phone-tone: #64283d; }
.camera-island {
  position: absolute; top: 8px; right: 7px; width: 68px; height: 67px;
  border: 2px solid #ffffff3b; border-radius: 17px; background: #0000001c;
  display: grid; grid-template-columns: 22px 22px; grid-template-rows: 22px 22px; gap: 3px; padding: 5px;
}
.camera-island span {
  display: block; border-radius: 50%; background: #11131a; border: 3px solid #858892;
}
.camera-island i, .camera-island b {
  position: absolute; width: 8px; height: 8px; border-radius: 50%; background: #e9e5d9; right: 48px; top: 42px;
}
.camera-island b { right: 10px; top: 44px; background: #141922; }
.apple-mark { position: absolute; top: 58%; left: 48%; transform: translate(-50%,-50%); color: #ffffff68; font-size: 24px; }
.dynamic-island { height: 13px; width: 48px; background: #05060a; border-radius: 20px; margin: 8px auto; position: relative; z-index: 2; }
.screen-art {
  position: absolute; inset: 0;
  background:
    radial-gradient(ellipse at 20% 25%, #f0b2cd 0, transparent 35%),
    radial-gradient(ellipse at 80% 55%, #a77caa 0, transparent 42%),
    linear-gradient(145deg, #51283f, #1b243c 75%);
}
.product-title-row { display: flex; justify-content: space-between; align-items: start; gap: 12px; }
.product-title-row h3 { font-size: 23px; font-weight: 900; }
.product-subtitle { color: #718096; direction: ltr; text-align: right; font-size: 12px; margin-top: 2px; }
.data-tag { flex: 0 0 auto; padding: 6px 10px; border-radius: 20px; background: #e8f5ed; color: #257247; font-size: 11px; font-weight: 800; }
.data-tag.pending { background: #fff3dd; color: #916a25; }
.option-group { margin-top: 22px; }
.option-label { display: block; margin-bottom: 9px; font-size: 13px; font-weight: 900; }
.color-options { display: flex; flex-wrap: wrap; gap: 9px; }
.color-option {
  display: inline-flex; align-items: center; gap: 7px; padding: 7px 10px;
  border: 1px solid #e0e4ec; border-radius: 25px; background: white;
  color: #344054; font: inherit; font-size: 12px; cursor: pointer;
}
.color-option.chosen { border-color: #18243c; box-shadow: 0 0 0 1px #18243c; }
.color-dot { width: 20px; height: 20px; border-radius: 50%; border: 1px solid #9aa3b2; display: inline-block; }
.storage-select {
  width: 100%; max-width: 320px; padding: 11px 13px; border: 1px solid #d9deea;
  border-radius: 9px; background: white; color: #172033; font: inherit;
}
.spec-strip { display: flex; gap: 12px; margin-top: 20px; }
.spec-strip div { flex: 1; padding: 12px; border-radius: 11px; background: #f6f7fa; }
.spec-strip strong, .spec-strip span { display: block; }
.spec-strip strong { font-size: 15px; }
.spec-strip span { margin-top: 3px; color: #788295; font-size: 10px; }
.price-toggle { margin-top: 22px; }
.price-toggle button { font-size: 12px; padding: 8px 14px; }
.selected-price {
  margin-top: 13px; padding: 16px; border-radius: 13px;
  background: #101d38; color: white; display: flex; align-items: center;
  justify-content: space-between; gap: 12px; flex-wrap: wrap;
}
.selected-price span, .selected-price em { display: block; color: #d4dbea; font-size: 11px; font-style: normal; }
.selected-price strong { display: block; margin: 4px 0; color: #f4c46c; font-size: 27px; }
.selected-price small { font-size: 13px; }
.price-caption { max-width: 170px; line-height: 1.7; }
.price-table-wrap { overflow-x: auto; margin-top: 15px; }
.price-table { width: 100%; border-collapse: collapse; font-size: 12px; text-align: center; white-space: nowrap; }
.price-table th, .price-table td { padding: 11px 8px; border-bottom: 1px solid #edf0f4; }
.price-table thead { background: #f5f6f9; }
.price-table tbody tr.active { background: #fff5e3; font-weight: 900; }
.bulk-note, .source-note { font-size: 11px; line-height: 1.9; color: #687286; margin-top: 14px; }
.bulk-note strong { color: #26354f; }
.missing-price {
  margin-top: 24px; padding: 18px; border: 1px dashed #d3b77d;
  border-radius: 12px; background: #fffaf0; color: #735421; line-height: 1.9;
}
.missing-price p { margin-top: 5px; font-size: 12px; }
.quote-button {
  display: block; margin-top: 18px; padding: 13px 18px; border-radius: 10px;
  background: #d7a54a; color: #111c35; text-align: center; font-weight: 900;
}
.quote-button:hover { background: #c18d31; }
.source-note { border-top: 1px solid #edf0f4; padding-top: 12px; }
@media (max-width: 760px) {
  .iphone-catalog { padding: 45px 4%; }
  .catalog-panel { padding: 17px; }
  .catalog-product { grid-template-columns: 1fr; gap: 22px; }
  .product-visual { min-height: 270px; }
  .phone-back, .phone-front { width: 102px; height: 215px; }
  .spec-strip { flex-direction: column; }
  .selected-price { align-items: flex-start; flex-direction: column; }
}
</style>
