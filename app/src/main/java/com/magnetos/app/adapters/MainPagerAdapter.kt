package com.magnetos.app.adapters

import androidx.fragment.app.Fragment
import androidx.fragment.app.FragmentActivity
import androidx.viewpager2.adapter.FragmentStateAdapter
import com.magnetos.app.fragments.*

class MainPagerAdapter(activity: FragmentActivity) : FragmentStateAdapter(activity) {
    
    override fun getItemCount(): Int = 4
    
    override fun createFragment(position: Int): Fragment {
        return when (position) {
            0 -> SensorFragment()
            1 -> MapFragment()
            2 -> LearnFragment()
            3 -> ProfileFragment()
            else -> SensorFragment()
        }
    }
}
