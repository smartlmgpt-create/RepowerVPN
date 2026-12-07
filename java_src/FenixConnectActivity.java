package io.polyvpn;

import android.app.Activity;
import android.os.Bundle;

// این اکتیویتی نامرئی است و فقط برای فراخوانی موتور از داخل HTML ساخته شده
public class FenixConnectActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        FenixEngine.connect(this);
        finish(); // بستن فوری تا کاربر متوجه تغییر صفحه نشود
    }
}