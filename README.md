# Blazor WebAssembly و Tailwind CSS

در VS Code پوشهٔ `Blazor_Starter` را باز کنید. فایل `BlazorApp.csproj` و اسکریپت `setup.cmd` هر دو در همین پوشه هستند. پس از نصب Node.js LTS (همراه با npm) و SDK دات‌نت ۱۱، این دستورها را در ترمینال PowerShell همان پوشه اجرا کنید.

```powershell
.\setup.cmd
npm.cmd run dev
```

اسکریپت راه‌اندازی وابستگی‌های npm و NuGet را نصب می‌کند و پروژه را می‌سازد. برای توسعه، `npm.cmd run dev` را یک‌بار اجرا کنید و ترمینال را باز بگذارید. این دستور Tailwind و Blazor را هم‌زمان در حالت Watch اجرا می‌کند. پس از ذخیرهٔ تغییرات در صفحه‌های Razor یا فایل Tailwind، مرورگر به‌روزرسانی می‌شود. برای پایان دادن به حالت توسعه، `Ctrl+C` را بزنید.

در پنل **Extensions** عبارت `@recommended` را جست‌وجو کنید. **C# Dev Kit** پشتیبانی C# و Razor را فراهم می‌کند و **Tailwind CSS IntelliSense** پیشنهاد کلاس‌ها را در فایل‌های Razor فعال می‌کند.

Tailwind هنگام `dotnet build` و `dotnet publish` هم کامپایل می‌شود. فایل ورودی Tailwind در `Styles/tailwind.css` قرار دارد و خروجی آن در `wwwroot/css/tailwind.css` تولید می‌شود.

این نمونه را می‌توانید در یک کامپوننت Razor استفاده کنید.

```razor
<p class="font-semibold text-sky-700">Hello from Tailwind!</p>
```
