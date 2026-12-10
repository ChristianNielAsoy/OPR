// Hand-generated from supabase/migrations/20261201000002_schema.sql
// Regenerate with: npx supabase gen types typescript --db-url <url> > src/types/database.ts
export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[]

export type Database = {
  public: {
    Tables: {
      areas: {
        Row: {
          level: string
          name: string
          parent_code: string | null
          psgc_code: string
        }
        Insert: {
          level: string
          name: string
          parent_code?: string | null
          psgc_code: string
        }
        Update: {
          level?: string
          name?: string
          parent_code?: string | null
          psgc_code?: string
        }
        Relationships: [
          {
            foreignKeyName: 'areas_parent_code_fkey'
            columns: ['parent_code']
            referencedRelation: 'areas'
            referencedColumns: ['psgc_code']
          },
        ]
      }
      collection_variants: {
        Row: {
          collection_id: string
          variant_id: string
        }
        Insert: {
          collection_id: string
          variant_id: string
        }
        Update: {
          collection_id?: string
          variant_id?: string
        }
        Relationships: [
          {
            foreignKeyName: 'collection_variants_collection_id_fkey'
            columns: ['collection_id']
            referencedRelation: 'collections'
            referencedColumns: ['id']
          },
          {
            foreignKeyName: 'collection_variants_variant_id_fkey'
            columns: ['variant_id']
            referencedRelation: 'variants'
            referencedColumns: ['id']
          },
        ]
      }
      collections: {
        Row: {
          created_at: string
          id: string
          name: string
          user_id: string
        }
        Insert: {
          created_at?: string
          id?: string
          name: string
          user_id: string
        }
        Update: {
          created_at?: string
          id?: string
          name?: string
          user_id?: string
        }
        Relationships: []
      }
      grocery_items: {
        Row: {
          created_at: string
          from_variant: string | null
          id: string
          name: string
          user_id: string
        }
        Insert: {
          created_at?: string
          from_variant?: string | null
          id?: string
          name: string
          user_id: string
        }
        Update: {
          created_at?: string
          from_variant?: string | null
          id?: string
          name?: string
          user_id?: string
        }
        Relationships: []
      }
      meal_plan_meals: {
        Row: {
          day_of_week: number
          dish_name: string
          id: string
          user_id: string
          variant_id: string
          variant_title: string
          week_iso: string
        }
        Insert: {
          day_of_week: number
          dish_name: string
          id?: string
          user_id: string
          variant_id: string
          variant_title: string
          week_iso: string
        }
        Update: {
          day_of_week?: number
          dish_name?: string
          id?: string
          user_id?: string
          variant_id?: string
          variant_title?: string
          week_iso?: string
        }
        Relationships: [
          {
            foreignKeyName: 'meal_plan_meals_variant_id_fkey'
            columns: ['variant_id']
            referencedRelation: 'variants'
            referencedColumns: ['id']
          },
        ]
      }
      user_settings: {
        Row: {
          excluded_staple_ids: string[]
          staples_on: boolean
          use_it_up: boolean
          user_id: string
        }
        Insert: {
          excluded_staple_ids?: string[]
          staples_on?: boolean
          use_it_up?: boolean
          user_id: string
        }
        Update: {
          excluded_staple_ids?: string[]
          staples_on?: boolean
          use_it_up?: boolean
          user_id?: string
        }
        Relationships: []
      }
      cooked_log: {
        Row: {
          cooked_on: string
          id: string
          note: string | null
          rating: number | null
          user_id: string
          variant_id: string
        }
        Insert: {
          cooked_on?: string
          id?: string
          note?: string | null
          rating?: number | null
          user_id: string
          variant_id: string
        }
        Update: {
          cooked_on?: string
          id?: string
          note?: string | null
          rating?: number | null
          user_id?: string
          variant_id?: string
        }
        Relationships: [
          {
            foreignKeyName: 'cooked_log_variant_id_fkey'
            columns: ['variant_id']
            referencedRelation: 'variants'
            referencedColumns: ['id']
          },
        ]
      }
      dishes: {
        Row: {
          category: string | null
          description: string | null
          id: string
          name: string
        }
        Insert: {
          category?: string | null
          description?: string | null
          id?: string
          name: string
        }
        Update: {
          category?: string | null
          description?: string | null
          id?: string
          name?: string
        }
        Relationships: []
      }
      favorites: {
        Row: {
          user_id: string
          variant_id: string
        }
        Insert: {
          user_id: string
          variant_id: string
        }
        Update: {
          user_id?: string
          variant_id?: string
        }
        Relationships: [
          {
            foreignKeyName: 'favorites_variant_id_fkey'
            columns: ['variant_id']
            referencedRelation: 'variants'
            referencedColumns: ['id']
          },
        ]
      }
      group_areas: {
        Row: {
          area_code: string
          group_id: string
          is_primary: boolean
          share: number | null
        }
        Insert: {
          area_code: string
          group_id: string
          is_primary?: boolean
          share?: number | null
        }
        Update: {
          area_code?: string
          group_id?: string
          is_primary?: boolean
          share?: number | null
        }
        Relationships: [
          {
            foreignKeyName: 'group_areas_area_code_fkey'
            columns: ['area_code']
            referencedRelation: 'areas'
            referencedColumns: ['psgc_code']
          },
          {
            foreignKeyName: 'group_areas_group_id_fkey'
            columns: ['group_id']
            referencedRelation: 'groups'
            referencedColumns: ['id']
          },
        ]
      }
      groups: {
        Row: {
          id: string
          name: string
          parent_id: string | null
          tier: number
        }
        Insert: {
          id?: string
          name: string
          parent_id?: string | null
          tier: number
        }
        Update: {
          id?: string
          name?: string
          parent_id?: string | null
          tier?: number
        }
        Relationships: [
          {
            foreignKeyName: 'groups_parent_id_fkey'
            columns: ['parent_id']
            referencedRelation: 'groups'
            referencedColumns: ['id']
          },
        ]
      }
      ingredient_aliases: {
        Row: {
          alias: string
          id: string
          ingredient_id: string
        }
        Insert: {
          alias: string
          id?: string
          ingredient_id: string
        }
        Update: {
          alias?: string
          id?: string
          ingredient_id?: string
        }
        Relationships: [
          {
            foreignKeyName: 'ingredient_aliases_ingredient_id_fkey'
            columns: ['ingredient_id']
            referencedRelation: 'ingredient_master'
            referencedColumns: ['id']
          },
        ]
      }
      ingredient_master: {
        Row: {
          carbs_g: number | null
          category: string | null
          edible_pct: number | null
          fat_g: number | null
          grams_per_unit: number | null
          id: string
          image_url: string | null
          is_staple: boolean
          kcal_per_100g: number | null
          name: string
          nutrient_source: string | null
          parent_id: string | null
          protein_g: number | null
          sodium_mg: number | null
          where_to_find: string | null
        }
        Insert: {
          carbs_g?: number | null
          category?: string | null
          edible_pct?: number | null
          fat_g?: number | null
          grams_per_unit?: number | null
          id?: string
          image_url?: string | null
          is_staple?: boolean
          kcal_per_100g?: number | null
          name: string
          nutrient_source?: string | null
          parent_id?: string | null
          protein_g?: number | null
          sodium_mg?: number | null
          where_to_find?: string | null
        }
        Update: {
          carbs_g?: number | null
          category?: string | null
          edible_pct?: number | null
          fat_g?: number | null
          grams_per_unit?: number | null
          id?: string
          image_url?: string | null
          is_staple?: boolean
          kcal_per_100g?: number | null
          name?: string
          nutrient_source?: string | null
          parent_id?: string | null
          protein_g?: number | null
          sodium_mg?: number | null
          where_to_find?: string | null
        }
        Relationships: [
          {
            foreignKeyName: 'ingredient_master_parent_id_fkey'
            columns: ['parent_id']
            referencedRelation: 'ingredient_master'
            referencedColumns: ['id']
          },
        ]
      }
      pantry_items: {
        Row: {
          expires_on: string | null
          id: string
          ingredient_id: string
          qty: number | null
          unit: string | null
          user_id: string
        }
        Insert: {
          expires_on?: string | null
          id?: string
          ingredient_id: string
          qty?: number | null
          unit?: string | null
          user_id: string
        }
        Update: {
          expires_on?: string | null
          id?: string
          ingredient_id?: string
          qty?: number | null
          unit?: string | null
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: 'pantry_items_ingredient_id_fkey'
            columns: ['ingredient_id']
            referencedRelation: 'ingredient_master'
            referencedColumns: ['id']
          },
        ]
      }
      saved_swaps: {
        Row: {
          ingredient_id: string
          substitute_id: string
          user_id: string
        }
        Insert: {
          ingredient_id: string
          substitute_id: string
          user_id: string
        }
        Update: {
          ingredient_id?: string
          substitute_id?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: 'saved_swaps_ingredient_id_fkey'
            columns: ['ingredient_id']
            referencedRelation: 'ingredient_master'
            referencedColumns: ['id']
          },
          {
            foreignKeyName: 'saved_swaps_substitute_id_fkey'
            columns: ['substitute_id']
            referencedRelation: 'ingredient_master'
            referencedColumns: ['id']
          },
        ]
      }
      steps: {
        Row: {
          body: string
          id: string
          step_order: number
          variant_id: string
        }
        Insert: {
          body: string
          id?: string
          step_order: number
          variant_id: string
        }
        Update: {
          body?: string
          id?: string
          step_order?: number
          variant_id?: string
        }
        Relationships: [
          {
            foreignKeyName: 'steps_variant_id_fkey'
            columns: ['variant_id']
            referencedRelation: 'variants'
            referencedColumns: ['id']
          },
        ]
      }
      substitutions: {
        Row: {
          context: string | null
          effect_note: string | null
          id: string
          ingredient_id: string
          quality: string
          ratio: number
          substitute_id: string
        }
        Insert: {
          context?: string | null
          effect_note?: string | null
          id?: string
          ingredient_id: string
          quality: string
          ratio?: number
          substitute_id: string
        }
        Update: {
          context?: string | null
          effect_note?: string | null
          id?: string
          ingredient_id?: string
          quality?: string
          ratio?: number
          substitute_id?: string
        }
        Relationships: [
          {
            foreignKeyName: 'substitutions_ingredient_id_fkey'
            columns: ['ingredient_id']
            referencedRelation: 'ingredient_master'
            referencedColumns: ['id']
          },
          {
            foreignKeyName: 'substitutions_substitute_id_fkey'
            columns: ['substitute_id']
            referencedRelation: 'ingredient_master'
            referencedColumns: ['id']
          },
        ]
      }
      variant_ingredients: {
        Row: {
          id: string
          ingredient_id: string
          optional: boolean
          prep_note: string | null
          qty: number | null
          role: string
          scalable: boolean
          section: string | null
          unit: string | null
          variant_id: string
        }
        Insert: {
          id?: string
          ingredient_id: string
          optional?: boolean
          prep_note?: string | null
          qty?: number | null
          role?: string
          scalable?: boolean
          section?: string | null
          unit?: string | null
          variant_id: string
        }
        Update: {
          id?: string
          ingredient_id?: string
          optional?: boolean
          prep_note?: string | null
          qty?: number | null
          role?: string
          scalable?: boolean
          section?: string | null
          unit?: string | null
          variant_id?: string
        }
        Relationships: [
          {
            foreignKeyName: 'variant_ingredients_ingredient_id_fkey'
            columns: ['ingredient_id']
            referencedRelation: 'ingredient_master'
            referencedColumns: ['id']
          },
          {
            foreignKeyName: 'variant_ingredients_variant_id_fkey'
            columns: ['variant_id']
            referencedRelation: 'variants'
            referencedColumns: ['id']
          },
        ]
      }
      variant_notes: {
        Row: {
          body: string
          id: string
          user_id: string
          variant_id: string
        }
        Insert: {
          body: string
          id?: string
          user_id: string
          variant_id: string
        }
        Update: {
          body?: string
          id?: string
          user_id?: string
          variant_id?: string
        }
        Relationships: [
          {
            foreignKeyName: 'variant_notes_variant_id_fkey'
            columns: ['variant_id']
            referencedRelation: 'variants'
            referencedColumns: ['id']
          },
        ]
      }
      variants: {
        Row: {
          authenticity: string | null
          base_servings: number
          dish_id: string
          flavor_tags: string[] | null
          group_id: string | null
          id: string
          image_url: string | null
          nutrition_override: Json | null
          origin_area_code: string | null
          source_url: string | null
          status: string
          technique: string | null
          time_mins: number | null
          title: string
        }
        Insert: {
          authenticity?: string | null
          base_servings?: number
          dish_id: string
          flavor_tags?: string[] | null
          group_id?: string | null
          id?: string
          image_url?: string | null
          nutrition_override?: Json | null
          origin_area_code?: string | null
          source_url?: string | null
          status?: string
          technique?: string | null
          time_mins?: number | null
          title: string
        }
        Update: {
          authenticity?: string | null
          base_servings?: number
          dish_id?: string
          flavor_tags?: string[] | null
          group_id?: string | null
          id?: string
          image_url?: string | null
          nutrition_override?: Json | null
          origin_area_code?: string | null
          source_url?: string | null
          status?: string
          technique?: string | null
          time_mins?: number | null
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: 'variants_dish_id_fkey'
            columns: ['dish_id']
            referencedRelation: 'dishes'
            referencedColumns: ['id']
          },
          {
            foreignKeyName: 'variants_group_id_fkey'
            columns: ['group_id']
            referencedRelation: 'groups'
            referencedColumns: ['id']
          },
          {
            foreignKeyName: 'variants_origin_area_code_fkey'
            columns: ['origin_area_code']
            referencedRelation: 'areas'
            referencedColumns: ['psgc_code']
          },
        ]
      }
    }
    Views: Record<string, never>
    Functions: Record<string, never>
    Enums: Record<string, never>
    CompositeTypes: Record<string, never>
  }
}

export type Tables<T extends keyof Database['public']['Tables']> =
  Database['public']['Tables'][T]['Row']

export type TablesInsert<T extends keyof Database['public']['Tables']> =
  Database['public']['Tables'][T]['Insert']

export type TablesUpdate<T extends keyof Database['public']['Tables']> =
  Database['public']['Tables'][T]['Update']
