import { supabase } from '@/lib/supabase'
import type { Activity } from '@/types'

export const activityService = {
  async getMyActivity(): Promise<Activity[]> {

    const sessionResponse = await supabase.auth.getSession()
    if (!sessionResponse.data?.session) throw new Error('Not signed in')
    
    const { session } = sessionResponse.data
    const { data, error } = await supabase
      .from<'activities', Activity>('activities')
      .select('*')
      .eq('user_id', session.user.id)

    if (error) throw error
    return data ?? []
  },
}