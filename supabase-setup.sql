-- THE CONGRESS LIBRARY
-- Database setup and publisher access

CREATE TABLE IF NOT EXISTS public.publisher_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'publisher'
        CHECK (role IN ('admin', 'publisher')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.publisher_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own publisher profile"
ON public.publisher_profiles
FOR SELECT
TO authenticated
USING (auth.uid() = id);

CREATE POLICY "Admins can manage publisher profiles"
ON public.publisher_profiles
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.publisher_profiles p
        WHERE p.id = auth.uid()
        AND p.role = 'admin'
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.publisher_profiles p
        WHERE p.id = auth.uid()
        AND p.role = 'admin'
    )
);
