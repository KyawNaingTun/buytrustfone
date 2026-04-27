export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "14.5"
  }
  public: {
    Tables: {
      brand_translations: {
        Row: {
          brand_id: string
          created_at: string | null
          id: string
          lang_code: string
          name: string
          updated_at: string | null
        }
        Insert: {
          brand_id: string
          created_at?: string | null
          id?: string
          lang_code: string
          name: string
          updated_at?: string | null
        }
        Update: {
          brand_id?: string
          created_at?: string | null
          id?: string
          lang_code?: string
          name?: string
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "brand_translations_brand_id_fkey"
            columns: ["brand_id"]
            isOneToOne: false
            referencedRelation: "brands"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "brand_translations_lang_code_fkey"
            columns: ["lang_code"]
            isOneToOne: false
            referencedRelation: "languages"
            referencedColumns: ["code"]
          },
        ]
      }
      brands: {
        Row: {
          created_at: string | null
          id: string
          logo_url: string | null
          slug: string
          sort: number
        }
        Insert: {
          created_at?: string | null
          id?: string
          logo_url?: string | null
          slug: string
          sort?: number
        }
        Update: {
          created_at?: string | null
          id?: string
          logo_url?: string | null
          slug?: string
          sort?: number
        }
        Relationships: []
      }
      categories: {
        Row: {
          id: string
          slug: string
          sort: number
        }
        Insert: {
          id?: string
          slug: string
          sort?: number
        }
        Update: {
          id?: string
          slug?: string
          sort?: number
        }
        Relationships: []
      }
      category_translations: {
        Row: {
          category_id: string
          created_at: string | null
          id: string
          lang_code: string
          name: string
          updated_at: string | null
        }
        Insert: {
          category_id: string
          created_at?: string | null
          id?: string
          lang_code: string
          name: string
          updated_at?: string | null
        }
        Update: {
          category_id?: string
          created_at?: string | null
          id?: string
          lang_code?: string
          name?: string
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "category_translations_category_id_fkey"
            columns: ["category_id"]
            isOneToOne: false
            referencedRelation: "categories"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "category_translations_lang_code_fkey"
            columns: ["lang_code"]
            isOneToOne: false
            referencedRelation: "languages"
            referencedColumns: ["code"]
          },
        ]
      }
      collection_devices: {
        Row: {
          collection_id: string
          created_at: string
          device_id: string
          sort: number
        }
        Insert: {
          collection_id: string
          created_at?: string
          device_id: string
          sort?: number
        }
        Update: {
          collection_id?: string
          created_at?: string
          device_id?: string
          sort?: number
        }
        Relationships: [
          {
            foreignKeyName: "collection_devices_collection_id_fkey"
            columns: ["collection_id"]
            isOneToOne: false
            referencedRelation: "collections"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "collection_devices_device_id_fkey"
            columns: ["device_id"]
            isOneToOne: false
            referencedRelation: "devices"
            referencedColumns: ["id"]
          },
        ]
      }
      collection_translations: {
        Row: {
          collection_id: string
          created_at: string | null
          description: string | null
          id: string
          lang_code: string
          name: string
          updated_at: string | null
        }
        Insert: {
          collection_id: string
          created_at?: string | null
          description?: string | null
          id?: string
          lang_code: string
          name: string
          updated_at?: string | null
        }
        Update: {
          collection_id?: string
          created_at?: string | null
          description?: string | null
          id?: string
          lang_code?: string
          name?: string
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "collection_translations_collection_id_fkey"
            columns: ["collection_id"]
            isOneToOne: false
            referencedRelation: "collections"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "collection_translations_lang_code_fkey"
            columns: ["lang_code"]
            isOneToOne: false
            referencedRelation: "languages"
            referencedColumns: ["code"]
          },
        ]
      }
      collections: {
        Row: {
          created_at: string | null
          id: string
          image_url: string | null
          slug: string
          sort: number | null
        }
        Insert: {
          created_at?: string | null
          id?: string
          image_url?: string | null
          slug: string
          sort?: number | null
        }
        Update: {
          created_at?: string | null
          id?: string
          image_url?: string | null
          slug?: string
          sort?: number | null
        }
        Relationships: []
      }
      condition_translations: {
        Row: {
          condition_id: string
          created_at: string | null
          description: string | null
          id: string
          lang_code: string
          name: string
          updated_at: string | null
        }
        Insert: {
          condition_id: string
          created_at?: string | null
          description?: string | null
          id?: string
          lang_code: string
          name: string
          updated_at?: string | null
        }
        Update: {
          condition_id?: string
          created_at?: string | null
          description?: string | null
          id?: string
          lang_code?: string
          name?: string
          updated_at?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "condition_translations_condition_id_fkey"
            columns: ["condition_id"]
            isOneToOne: false
            referencedRelation: "conditions"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "condition_translations_lang_code_fkey"
            columns: ["lang_code"]
            isOneToOne: false
            referencedRelation: "languages"
            referencedColumns: ["code"]
          },
        ]
      }
      conditions: {
        Row: {
          id: string
          slug: string
          sort: number
        }
        Insert: {
          id?: string
          slug: string
          sort?: number
        }
        Update: {
          id?: string
          slug?: string
          sort?: number
        }
        Relationships: []
      }
      conversation_participants: {
        Row: {
          conversation_id: string | null
          id: string
          joined_at: string | null
          last_read_at: string | null
          role: string
          user_id: string | null
        }
        Insert: {
          conversation_id?: string | null
          id?: string
          joined_at?: string | null
          last_read_at?: string | null
          role: string
          user_id?: string | null
        }
        Update: {
          conversation_id?: string | null
          id?: string
          joined_at?: string | null
          last_read_at?: string | null
          role?: string
          user_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "conversation_participants_conversation_id_fkey"
            columns: ["conversation_id"]
            isOneToOne: false
            referencedRelation: "conversations"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "conversation_participants_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      conversations: {
        Row: {
          buyer_id: string | null
          created_at: string | null
          device_id: string | null
          id: string
          is_group_chat: boolean | null
          seller_id: string | null
        }
        Insert: {
          buyer_id?: string | null
          created_at?: string | null
          device_id?: string | null
          id?: string
          is_group_chat?: boolean | null
          seller_id?: string | null
        }
        Update: {
          buyer_id?: string | null
          created_at?: string | null
          device_id?: string | null
          id?: string
          is_group_chat?: boolean | null
          seller_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "conversations_buyer_id_fkey"
            columns: ["buyer_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "conversations_device_id_fkey"
            columns: ["device_id"]
            isOneToOne: false
            referencedRelation: "devices"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "conversations_seller_id_fkey"
            columns: ["seller_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      device_images: {
        Row: {
          device_id: string | null
          id: string
          is_primary: boolean | null
          sort_order: number | null
          url: string
        }
        Insert: {
          device_id?: string | null
          id?: string
          is_primary?: boolean | null
          sort_order?: number | null
          url: string
        }
        Update: {
          device_id?: string | null
          id?: string
          is_primary?: boolean | null
          sort_order?: number | null
          url?: string
        }
        Relationships: [
          {
            foreignKeyName: "device_images_device_id_fkey"
            columns: ["device_id"]
            isOneToOne: false
            referencedRelation: "devices"
            referencedColumns: ["id"]
          },
        ]
      }
      devices: {
        Row: {
          brand_id: string | null
          category_id: string | null
          certificate_url: string | null
          condition_id: string | null
          created_at: string | null
          description: string | null
          features: string[] | null
          has_certificate: boolean | null
          id: string
          model: string | null
          price: number
          search_vector: unknown
          seller_id: string | null
          specifications: Json | null
          status: string | null
          store_warranty_months: number | null
          title: string
          updated_at: string | null
          warranty: string | null
          year: number | null
        }
        Insert: {
          brand_id?: string | null
          category_id?: string | null
          certificate_url?: string | null
          condition_id?: string | null
          created_at?: string | null
          description?: string | null
          features?: string[] | null
          has_certificate?: boolean | null
          id?: string
          model?: string | null
          price: number
          search_vector?: unknown
          seller_id?: string | null
          specifications?: Json | null
          status?: string | null
          store_warranty_months?: number | null
          title: string
          updated_at?: string | null
          warranty?: string | null
          year?: number | null
        }
        Update: {
          brand_id?: string | null
          category_id?: string | null
          certificate_url?: string | null
          condition_id?: string | null
          created_at?: string | null
          description?: string | null
          features?: string[] | null
          has_certificate?: boolean | null
          id?: string
          model?: string | null
          price?: number
          search_vector?: unknown
          seller_id?: string | null
          specifications?: Json | null
          status?: string | null
          store_warranty_months?: number | null
          title?: string
          updated_at?: string | null
          warranty?: string | null
          year?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "devices_brand_id_fkey"
            columns: ["brand_id"]
            isOneToOne: false
            referencedRelation: "brands"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "devices_category_id_fkey"
            columns: ["category_id"]
            isOneToOne: false
            referencedRelation: "categories"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "devices_condition_id_fkey"
            columns: ["condition_id"]
            isOneToOne: false
            referencedRelation: "conditions"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "devices_seller_id_fkey"
            columns: ["seller_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      languages: {
        Row: {
          code: string
          created_at: string | null
          is_default: boolean | null
          name: string
        }
        Insert: {
          code: string
          created_at?: string | null
          is_default?: boolean | null
          name: string
        }
        Update: {
          code?: string
          created_at?: string | null
          is_default?: boolean | null
          name?: string
        }
        Relationships: []
      }
      messages: {
        Row: {
          content: string | null
          conversation_id: string | null
          created_at: string | null
          id: string
          image_url: string | null
          is_flagged: boolean | null
          sender_id: string | null
          type: string
        }
        Insert: {
          content?: string | null
          conversation_id?: string | null
          created_at?: string | null
          id?: string
          image_url?: string | null
          is_flagged?: boolean | null
          sender_id?: string | null
          type?: string
        }
        Update: {
          content?: string | null
          conversation_id?: string | null
          created_at?: string | null
          id?: string
          image_url?: string | null
          is_flagged?: boolean | null
          sender_id?: string | null
          type?: string
        }
        Relationships: [
          {
            foreignKeyName: "messages_conversation_id_fkey"
            columns: ["conversation_id"]
            isOneToOne: false
            referencedRelation: "conversations"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "messages_sender_id_fkey"
            columns: ["sender_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      news_notifications: {
        Row: {
          action_type: string
          action_url: string | null
          body: string
          created_at: string
          created_by: string | null
          id: string
          sent_at: string | null
          status: string
          target: string
          title: string
        }
        Insert: {
          action_type?: string
          action_url?: string | null
          body: string
          created_at?: string
          created_by?: string | null
          id?: string
          sent_at?: string | null
          status?: string
          target?: string
          title: string
        }
        Update: {
          action_type?: string
          action_url?: string | null
          body?: string
          created_at?: string
          created_by?: string | null
          id?: string
          sent_at?: string | null
          status?: string
          target?: string
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "news_notifications_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      notifications: {
        Row: {
          created_at: string
          id: string
          is_read: boolean
          key: string | null
          params: Json
          type: string
          user_id: string
        }
        Insert: {
          created_at?: string
          id?: string
          is_read?: boolean
          key?: string | null
          params?: Json
          type?: string
          user_id: string
        }
        Update: {
          created_at?: string
          id?: string
          is_read?: boolean
          key?: string | null
          params?: Json
          type?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "notifications_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      ratings: {
        Row: {
          comment: string | null
          created_at: string | null
          device_id: string | null
          id: string
          ratee_id: string | null
          rater_id: string | null
          score: number | null
        }
        Insert: {
          comment?: string | null
          created_at?: string | null
          device_id?: string | null
          id?: string
          ratee_id?: string | null
          rater_id?: string | null
          score?: number | null
        }
        Update: {
          comment?: string | null
          created_at?: string | null
          device_id?: string | null
          id?: string
          ratee_id?: string | null
          rater_id?: string | null
          score?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "ratings_device_id_fkey"
            columns: ["device_id"]
            isOneToOne: false
            referencedRelation: "devices"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ratings_ratee_id_fkey"
            columns: ["ratee_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ratings_rater_id_fkey"
            columns: ["rater_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      safe_trading_requests: {
        Row: {
          admin_id: string | null
          buyer_id: string | null
          completed_at: string | null
          conversation_id: string | null
          created_at: string | null
          delivery_verified_at: string | null
          id: string
          payment_verified_at: string | null
          seller_id: string | null
          status: string | null
        }
        Insert: {
          admin_id?: string | null
          buyer_id?: string | null
          completed_at?: string | null
          conversation_id?: string | null
          created_at?: string | null
          delivery_verified_at?: string | null
          id?: string
          payment_verified_at?: string | null
          seller_id?: string | null
          status?: string | null
        }
        Update: {
          admin_id?: string | null
          buyer_id?: string | null
          completed_at?: string | null
          conversation_id?: string | null
          created_at?: string | null
          delivery_verified_at?: string | null
          id?: string
          payment_verified_at?: string | null
          seller_id?: string | null
          status?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "safe_trading_requests_admin_id_fkey"
            columns: ["admin_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "safe_trading_requests_buyer_id_fkey"
            columns: ["buyer_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "safe_trading_requests_conversation_id_fkey"
            columns: ["conversation_id"]
            isOneToOne: false
            referencedRelation: "conversations"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "safe_trading_requests_seller_id_fkey"
            columns: ["seller_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      users: {
        Row: {
          avatar_url: string | null
          city: string | null
          country: string | null
          created_at: string | null
          fcm_token: string | null
          id: string
          name: string | null
          phone: string | null
          state: string | null
          updated_at: string | null
        }
        Insert: {
          avatar_url?: string | null
          city?: string | null
          country?: string | null
          created_at?: string | null
          fcm_token?: string | null
          id: string
          name?: string | null
          phone?: string | null
          state?: string | null
          updated_at?: string | null
        }
        Update: {
          avatar_url?: string | null
          city?: string | null
          country?: string | null
          created_at?: string | null
          fcm_token?: string | null
          id?: string
          name?: string | null
          phone?: string | null
          state?: string | null
          updated_at?: string | null
        }
        Relationships: []
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      get_brands: {
        Args: { lang?: string }
        Returns: {
          id: string
          lang_code: string
          logo_url: string
          name: string
          slug: string
        }[]
      }
      get_categories: {
        Args: { lang?: string }
        Returns: {
          id: string
          lang_code: string
          name: string
          slug: string
        }[]
      }
      get_collections: {
        Args: { lang?: string }
        Returns: {
          description: string
          id: string
          image_url: string
          lang_code: string
          name: string
          slug: string
          sort: number
        }[]
      }
      get_conditions: {
        Args: { lang?: string }
        Returns: {
          description: string
          id: string
          lang_code: string
          name: string
          slug: string
          sort: number
        }[]
      }
      get_unread_notification_count: {
        Args: { p_user_id: string }
        Returns: number
      }
      get_user_conversations: {
        Args: { p_user_id: string }
        Returns: {
          buyer_id: string
          created_at: string
          device_id: string
          device_image_url: string
          device_title: string
          id: string
          is_group_chat: boolean
          last_message: string
          last_message_at: string
          last_read_at: string
          other_user_avatar_url: string
          other_user_id: string
          other_user_name: string
          seller_id: string
          unread_count: number
        }[]
      }
      search_devices: {
        Args: {
          p_brand_id?: string
          p_category_id?: string
          p_condition_id?: string
          p_limit?: number
          p_max_price?: number
          p_min_price?: number
          p_page?: number
          p_processor?: string
          p_ram?: string
          p_sort?: string
          p_status?: string
          p_storage?: string
          search_query?: string
        }
        Returns: {
          brand_id: string
          category_id: string
          condition_id: string
          created_at: string
          features: string[]
          has_certificate: boolean
          id: string
          model: string
          price: number
          primary_image_url: string
          rank: number
          seller_id: string
          specifications: Json
          status: string
          store_warranty_months: number
          title: string
          total_count: number
          warranty: string
        }[]
      }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {},
  },
} as const
