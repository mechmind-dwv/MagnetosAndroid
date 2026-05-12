package com.magnetos.app

import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Bundle
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.viewpager2.widget.ViewPager2
import com.google.android.material.tabs.TabLayout
import com.google.android.material.tabs.TabLayoutMediator
import com.magnetos.app.adapters.MainPagerAdapter

class MainActivity : AppCompatActivity(), SensorEventListener {
    
    private lateinit var sensorManager: SensorManager
    private var magnetometerSensor: Sensor? = null
    private var lastMagneticValue = 0f
    
    private lateinit var tabLayout: TabLayout
    private lateinit var viewPager: ViewPager2
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
        
        setupSensors()
        setupTabs()
    }
    
    private fun setupSensors() {
        sensorManager = getSystemService(SENSOR_SERVICE) as SensorManager
        magnetometerSensor = sensorManager.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
        
        if (magnetometerSensor == null) {
            Toast.makeText(this, "Este dispositivo no tiene magnetómetro", Toast.LENGTH_LONG).show()
        }
    }
    
    private fun setupTabs() {
        tabLayout = findViewById(R.id.tabLayout)
        viewPager = findViewById(R.id.viewPager)
        
        val adapter = MainPagerAdapter(this)
        viewPager.adapter = adapter
        
        TabLayoutMediator(tabLayout, viewPager) { tab, position ->
            when (position) {
                0 -> tab.text = "Sensor"
                1 -> tab.text = "Mapa"
                2 -> tab.text = "Aprender"
                3 -> tab.text = "Perfil"
            }
        }.attach()
    }
    
    override fun onSensorChanged(event: SensorEvent?) {
        event?.let {
            if (it.sensor.type == Sensor.TYPE_MAGNETIC_FIELD) {
                val x = it.values[0]
                val y = it.values[1]
                val z = it.values[2]
                lastMagneticValue = Math.sqrt((x * x + y * y + z * z).toDouble()).toFloat()
                
                // Actualizar UI del fragmento actual
                val currentFragment = supportFragmentManager.findFragmentByTag("fragment_${viewPager.currentItem}")
                (currentFragment as? SensorFragment)?.updateMagnetometerReading(lastMagneticValue)
            }
        }
    }
    
    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        // No implementado
    }
    
    override fun onResume() {
        super.onResume()
        magnetometerSensor?.let {
            sensorManager.registerListener(this, it, SensorManager.SENSOR_DELAY_NORMAL)
        }
    }
    
    override fun onPause() {
        super.onPause()
        sensorManager.unregisterListener(this)
    }
    
    fun getCurrentMagneticValue(): Float = lastMagneticValue
}
