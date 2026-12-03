import { beforeEach, describe, expect, it } from '@jest/globals'
import { supabase } from '@/lib/supabase'
import { activityService } from '../activityService'
import { signInAs } from './supabaseTestClient'

const ARTIST_1 = '11111111-1111-1111-1111-111111111111'
const ARTIST_2 = '22222222-2222-2222-2222-222222222222'

beforeEach(async () => {
  await supabase.auth.signOut()
})

describe('activityService.getMyActivity', () => {
  it("returns the signed-in user's own activity", async () => {
    const user = await signInAs('artist1@email.com')
    await expect(activityService.getMyActivity()).resolves.toEqual([
      {
        user_id: ARTIST_1, kind: 'login', day: '2023-01-01', created_at: expect.any(String),
        }
    ])
    })
    
  it("returns an empty array for another artist's activity (RLS)", async () => {
    await signInAs('artist2@email.com')
    await expect(activityService.getMyActivity()).resolves.toEqual([])
  })
})