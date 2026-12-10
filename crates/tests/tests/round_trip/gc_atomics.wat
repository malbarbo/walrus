;; Every atomic access of a GC struct and array, each order, and a fence
;; of each order. No type is shared: walrus reads a shared type as unshared.
(module
  (type $s (struct (field $i (mut i32)) (field $b (mut i8))))
  (type $a (array (mut i32)))
  (type $p (array (mut i8)))

  (func (export "structs") (param $s (ref $s))
    (drop (struct.atomic.get seqcst $s $i (local.get $s)))
    (drop (struct.atomic.get acqrel $s $i (local.get $s)))
    (drop (struct.atomic.get_s seqcst $s $b (local.get $s)))
    (drop (struct.atomic.get_u acqrel $s $b (local.get $s)))
    (struct.atomic.set seqcst $s $i (local.get $s) (i32.const 1))
    (struct.atomic.set acqrel $s $b (local.get $s) (i32.const 2))
    (drop (struct.atomic.rmw.add seqcst $s $i (local.get $s) (i32.const 1)))
    (drop (struct.atomic.rmw.sub acqrel $s $i (local.get $s) (i32.const 1)))
    (drop (struct.atomic.rmw.and seqcst $s $i (local.get $s) (i32.const 1)))
    (drop (struct.atomic.rmw.or seqcst $s $i (local.get $s) (i32.const 1)))
    (drop (struct.atomic.rmw.xor seqcst $s $i (local.get $s) (i32.const 1)))
    (drop (struct.atomic.rmw.xchg seqcst $s $i (local.get $s) (i32.const 1)))
    (drop (struct.atomic.rmw.cmpxchg acqrel $s $i (local.get $s) (i32.const 0) (i32.const 1)))
  )

  (func (export "arrays") (param $a (ref $a)) (param $p (ref $p))
    (drop (array.atomic.get seqcst $a (local.get $a) (i32.const 0)))
    (drop (array.atomic.get_s acqrel $p (local.get $p) (i32.const 0)))
    (drop (array.atomic.get_u seqcst $p (local.get $p) (i32.const 0)))
    (array.atomic.set acqrel $a (local.get $a) (i32.const 0) (i32.const 1))
    (drop (array.atomic.rmw.add seqcst $a (local.get $a) (i32.const 0) (i32.const 1)))
    (drop (array.atomic.rmw.sub seqcst $a (local.get $a) (i32.const 0) (i32.const 1)))
    (drop (array.atomic.rmw.and acqrel $a (local.get $a) (i32.const 0) (i32.const 1)))
    (drop (array.atomic.rmw.or seqcst $a (local.get $a) (i32.const 0) (i32.const 1)))
    (drop (array.atomic.rmw.xor seqcst $a (local.get $a) (i32.const 0) (i32.const 1)))
    (drop (array.atomic.rmw.xchg seqcst $a (local.get $a) (i32.const 0) (i32.const 1)))
    (drop (array.atomic.rmw.cmpxchg seqcst $a (local.get $a) (i32.const 0) (i32.const 0) (i32.const 1)))
  )

  (func (export "fences")
    atomic.fence
    atomic.fence acqrel
  )
)

(; CHECK-ALL:
  (module
    (type $s (;0;) (struct (field (mut i32)) (field (mut i8))))
    (type $a (;1;) (array (mut i32)))
    (type $p (;2;) (array (mut i8)))
    (type (;3;) (func (param (ref $s))))
    (type (;4;) (func (param (ref $a) (ref $p))))
    (type (;5;) (func))
    (export "structs" (func 1))
    (export "arrays" (func 0))
    (export "fences" (func 2))
    (func (;0;) (type 4) (param (ref $a) (ref $p))
      local.get 0
      i32.const 0
      array.atomic.get seqcst $a
      drop
      local.get 1
      i32.const 0
      array.atomic.get_s acqrel $p
      drop
      local.get 1
      i32.const 0
      array.atomic.get_u seqcst $p
      drop
      local.get 0
      i32.const 0
      i32.const 1
      array.atomic.set acqrel $a
      local.get 0
      i32.const 0
      i32.const 1
      array.atomic.rmw.add seqcst $a
      drop
      local.get 0
      i32.const 0
      i32.const 1
      array.atomic.rmw.sub seqcst $a
      drop
      local.get 0
      i32.const 0
      i32.const 1
      array.atomic.rmw.and acqrel $a
      drop
      local.get 0
      i32.const 0
      i32.const 1
      array.atomic.rmw.or seqcst $a
      drop
      local.get 0
      i32.const 0
      i32.const 1
      array.atomic.rmw.xor seqcst $a
      drop
      local.get 0
      i32.const 0
      i32.const 1
      array.atomic.rmw.xchg seqcst $a
      drop
      local.get 0
      i32.const 0
      i32.const 0
      i32.const 1
      array.atomic.rmw.cmpxchg seqcst $a
      drop
    )
    (func (;1;) (type 3) (param (ref $s))
      local.get 0
      struct.atomic.get seqcst $s 0
      drop
      local.get 0
      struct.atomic.get acqrel $s 0
      drop
      local.get 0
      struct.atomic.get_s seqcst $s 1
      drop
      local.get 0
      struct.atomic.get_u acqrel $s 1
      drop
      local.get 0
      i32.const 1
      struct.atomic.set seqcst $s 0
      local.get 0
      i32.const 2
      struct.atomic.set acqrel $s 1
      local.get 0
      i32.const 1
      struct.atomic.rmw.add seqcst $s 0
      drop
      local.get 0
      i32.const 1
      struct.atomic.rmw.sub acqrel $s 0
      drop
      local.get 0
      i32.const 1
      struct.atomic.rmw.and seqcst $s 0
      drop
      local.get 0
      i32.const 1
      struct.atomic.rmw.or seqcst $s 0
      drop
      local.get 0
      i32.const 1
      struct.atomic.rmw.xor seqcst $s 0
      drop
      local.get 0
      i32.const 1
      struct.atomic.rmw.xchg seqcst $s 0
      drop
      local.get 0
      i32.const 0
      i32.const 1
      struct.atomic.rmw.cmpxchg acqrel $s 0
      drop
    )
    (func (;2;) (type 5)
      atomic.fence
      atomic.fence acqrel
    )
  )
;)
