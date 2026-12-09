//! Ids of eight bytes.
//!
//! `id_arena`'s own `Id` holds its index as a `usize` beside the arena's
//! `u32`, sixteen bytes once padded, and every instruction holding a type,
//! a local, a function or a memory carries one or more. A wasm module
//! cannot index more than 2^32 items of any kind, so here the index is a
//! `u32` too. The arena's number stays: an id is still told apart from the
//! same index in another arena, and compares, orders and hashes as
//! `id_arena`'s does.

use std::cmp::Ordering;
use std::fmt;
use std::hash::{Hash, Hasher};
use std::marker::PhantomData;

/// The id of a `T` in an arena.
pub struct Id<T> {
    idx: u32,
    arena_id: u32,
    _ty: PhantomData<fn() -> T>,
}

impl<T> fmt::Debug for Id<T> {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        f.debug_struct("Id").field("idx", &self.idx).finish()
    }
}

impl<T> Copy for Id<T> {}

impl<T> Clone for Id<T> {
    #[inline]
    fn clone(&self) -> Id<T> {
        *self
    }
}

impl<T> PartialEq for Id<T> {
    #[inline]
    fn eq(&self, rhs: &Self) -> bool {
        self.arena_id == rhs.arena_id && self.idx == rhs.idx
    }
}

impl<T> Eq for Id<T> {}

impl<T> Hash for Id<T> {
    #[inline]
    fn hash<H: Hasher>(&self, h: &mut H) {
        // As `id_arena`'s: the arena, then the index as a `usize`, so a
        // hasher that is told the width (`map::IdHasher` is not) sees the
        // same writes.
        self.arena_id.hash(h);
        (self.idx as usize).hash(h);
    }
}

impl<T> PartialOrd for Id<T> {
    fn partial_cmp(&self, rhs: &Self) -> Option<Ordering> {
        Some(self.cmp(rhs))
    }
}

impl<T> Ord for Id<T> {
    fn cmp(&self, rhs: &Self) -> Ordering {
        self.arena_id
            .cmp(&rhs.arena_id)
            .then(self.idx.cmp(&rhs.idx))
    }
}

impl<T> Id<T> {
    /// Get the index within the arena that this id refers to.
    #[inline]
    pub fn index(&self) -> usize {
        self.idx as usize
    }

    /// The arena this id is from.
    #[inline]
    pub(crate) fn arena(&self) -> u32 {
        self.arena_id
    }
}

/// The `id_arena::ArenaBehavior` whose ids are `Id`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Behavior<T> {
    _ty: PhantomData<fn() -> T>,
}

impl<T> id_arena::ArenaBehavior for Behavior<T> {
    type Id = Id<T>;

    #[inline]
    fn new_id(arena_id: u32, idx: usize) -> Id<T> {
        Id {
            idx: u32::try_from(idx).expect("an arena holds at most 2^32 items"),
            arena_id,
            _ty: PhantomData,
        }
    }

    #[inline]
    fn index(id: Id<T>) -> usize {
        id.idx as usize
    }

    #[inline]
    fn arena_id(id: Id<T>) -> u32 {
        id.arena_id
    }
}

/// An `id_arena::Arena` whose ids are `Id`.
pub type Arena<T> = id_arena::Arena<T, Behavior<T>>;
