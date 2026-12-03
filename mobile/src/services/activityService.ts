import { supabase } from '@/lib/supabase'
import type { Activity } from '@/types'

export const activityService = {
  async getMyActivity(): Promise<Activity[]> {
    const {
      data: { session },
    } = await supabase.auth.getSession()
    if (!session) throw new Error('Not signed in')

    const { data, error } = await supabase
      .from('activities')
      .select('*')
      .eq('user_id', session.user.id)

    if (error) throw error
    return data ?? []
  },
}